import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:speco/features/presets/domain/exam_preset.dart';

void main() {
  final json = jsonDecode(
    File('assets/data/exam_presets.json').readAsStringSync(),
  ) as Map<String, dynamic>;
  final exams = parseExams(json);
  ExamPreset get(String id) =>
      exams.expand((e) => e.presets).firstWhere((p) => p.id == id);

  test('the bundled library has every exam group in the brief', () {
    expect(
      exams.map((e) => e.id),
      containsAll(['ssc', 'upsc', 'ibps', 'nta', 'rrb', 'tnpsc', 'state-psc']),
    );
    for (final e in exams) {
      expect(e.presets, isNotEmpty);
    }
  });

  test('typed values are read correctly', () {
    final p = get('ibps-photo');
    expect((p.width, p.height), (200, 230));
    expect(p.window, const KbWindow(20, 50));
    expect(p.photoCapture, PhotoCapture.both);
    expect(get('upsc-photo').minPx, 350);
    expect(get('nta-certificate').pageSize, PdfPageSize.a4);
    expect(get('ssc-photo').photoCapture, PhotoCapture.live);
  });

  test('physical sizes agree with the pixels at their DPI', () {
    expect(LengthUnit.cm.toPx(3.5, 200), get('ssc-photo').width);
    expect(LengthUnit.cm.toPx(4.5, 200), get('ssc-photo').height);
    expect(LengthUnit.cm.toPx(6, 200), get('ssc-signature').width);
    expect(LengthUnit.mm.toPx(20, 200), get('ssc-signature').height);
  });

  test('presets survive a JSON round trip', () {
    for (final p in exams.expand((e) => e.presets)) {
      final again = ExamPreset.fromJson(
        jsonDecode(jsonEncode(p.toJson())) as Map<String, dynamic>,
      );
      expect(again.toJson(), p.toJson());
    }
  });

  test('bad data is rejected', () {
    Map<String, dynamic> base() => get('ibps-photo').toJson();
    expect(
      () => ExamPreset.fromJson(base()..['format'] = 'gif'),
      throwsFormatException,
    );
    expect(
      () => ExamPreset.fromJson(base()..['minKb'] = 60),
      throwsFormatException,
    );
    expect(
      () => ExamPreset.fromJson(base()..['width'] = 0),
      throwsFormatException,
    );
    expect(
      () => parseExams({'schemaVersion': 2, 'exams': <Object>[]}),
      throwsFormatException,
    );
  });

  group('overrides', () {
    final p = get('ibps-photo');
    test('mark only what changed and never touch the preset', () {
      final o = p.withOverrides(const SpecOverrides(maxKb: 60, width: 200));
      expect(o.changed, {SpecField.maxKb});
      expect(o.window, const KbWindow(20, 60));
      expect((o.width, o.height), (200, 230));
      expect(p.window.maxKb, 50);
    });
    test('typing the original value clears the mark', () {
      expect(
        p.withOverrides(const SpecOverrides(maxKb: 50)).isOverridden,
        isFalse,
      );
    });
    test('changing the size drops the cm label', () {
      final s = get('ssc-photo');
      expect(
        s.withOverrides(const SpecOverrides(width: 300)).sizeLabel,
        isNull,
      );
      expect(
        s.withOverrides(const SpecOverrides(maxKb: 60)).sizeLabel,
        '3.5×4.5 cm',
      );
    });
    test('limits', () {
      SpecProblem? v(double lo, double hi, [int? w]) =>
          validateSpec(minKb: lo, maxKb: hi, width: w);
      expect(v(20, 50, 200), isNull);
      expect(v(50, 50), SpecProblem.minAboveMax);
      expect(v(60, 50), SpecProblem.minAboveMax);
      expect(v(0, 1), SpecProblem.maxKb);
      expect(v(0, 10241), SpecProblem.maxKb);
      expect(v(0, 50, 15), SpecProblem.size);
      expect(v(0, 50, 6001), SpecProblem.size);
      expect(v(0, 50, 16), isNull);
    });
  });

  test('status: near still passes, outside fails', () {
    const w = KbWindow(20, 50);
    expect(w.status(45500), SizeStatus.ready);
    expect(w.status(49200), SizeStatus.near);
    expect(w.status(20600), SizeStatus.near);
    expect(w.status(50001), SizeStatus.over);
    expect(
      w.status(20100),
      SizeStatus.under,
      reason: '20.1 KB fails a 1,024-byte portal',
    );
    expect(SizeStatus.near.passes, isTrue);
    expect(const KbWindow(0, 300).status(5000), SizeStatus.ready);
  });

  test('titles and file names', () {
    expect(get('ibps-photo').title, 'IBPS photo');
    expect(get('ibps-photo').fileStem, 'IBPS_Photo_200x230');
    expect(get('nta-certificate').fileStem, 'NEET_Certificate');
  });

  group('search', () {
    List<String> find(String q, [DocumentKind? k]) => [
      for (final e in searchExams(exams, q, kind: k))
        ...e.presets.map((p) => p.id),
    ];
    test('matches exams, aliases and documents', () {
      expect(find('cgl'), containsAll(['ssc-photo', 'ssc-signature']));
      expect(find('bank sign'), ['ibps-signature']);
      expect(find('railway'), contains('rrb-photo'));
      expect(find('zzz'), isEmpty);
      expect(find('', DocumentKind.thumb), ['ibps-thumb']);
    });
  });
}
