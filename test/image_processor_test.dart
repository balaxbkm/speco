import 'dart:math' as math;
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:speco/features/editor/data/image_processor_service.dart';
import 'package:speco/features/presets/domain/exam_preset.dart';

/// Photo-like test picture: gradient, shapes and some sensor noise.
Uint8List picture(int w, int h, {double noise = 14, int seed = 1}) {
  final r = math.Random(seed), out = Uint8List(w * h * 4);
  for (var y = 0, i = 0; y < h; y++) {
    for (var x = 0; x < w; x++, i += 4) {
      final face =
          math.pow((x / w - .5) / .28, 2) + math.pow((y / h - .45) / .33, 2) <
          1;
      final n = (r.nextDouble() - .5) * noise;
      out[i] = ((face ? 190 : 225 - 50 * x / w) + n).clamp(0, 255).toInt();
      out[i + 1] = ((face ? 130 : 220 - 30 * y / h) + n).clamp(0, 255).toInt();
      out[i + 2] = ((face ? 95 : 205) + n).clamp(0, 255).toInt();
      out[i + 3] = 255;
    }
  }
  return out;
}

Uint8List flat(int w, int h) =>
    Uint8List(w * h * 4)..fillRange(0, w * h * 4, 255);

EncodedImage run(
  Uint8List rgba,
  int w,
  int h,
  KbWindow win, {
  int? target,
  OutputFormat format = OutputFormat.jpeg,
  int? dpi,
}) => encodeToWindow(
  EncodeRequest(
    rgba: rgba,
    width: w,
    height: h,
    window: win,
    targetBytes: target,
    format: format,
    dpi: dpi,
  ),
);

void main() {
  const cases = {
    'IBPS photo': (200, 230, 20.0, 50.0),
    'IBPS signature': (140, 60, 10.0, 20.0),
    'SSC photo': (276, 354, 20.0, 50.0),
    'SSC signature': (472, 157, 10.0, 20.0),
    'RRB signature': (472, 157, 30.0, 49.0),
    'NTA signature': (472, 157, 4.0, 30.0),
    'NTA postcard': (800, 1200, 10.0, 200.0),
    'UPSC photo': (600, 600, 20.0, 300.0),
    'IBPS declaration': (800, 400, 50.0, 100.0),
  };
  for (final MapEntry(key: name, value: (w, h, lo, hi)) in cases.entries) {
    for (final (label, src) in [
      ('photo', picture(w, h)),
      ('blank', flat(w, h)),
      ('noisy', picture(w, h, noise: 120)),
    ]) {
      test('$name from a $label source lands inside both KB readings', () {
        final win = KbWindow(lo, hi);
        final r = run(src, w, h, win);
        expect(r.fits, isTrue);
        expect(r.bytes.length, inInclusiveRange(lo * 1024, hi * 1000));
        final d = img.decodeJpg(r.bytes)!;
        expect((d.width, d.height), (w, h));
      });
    }
  }

  test('aims near the target, not just anywhere in the window', () {
    const win = KbWindow(20, 200);
    final r = run(picture(600, 600), 600, 600, win, target: 90000);
    expect(r.padded, isFalse);
    expect(r.bytes.length, inInclusiveRange(75000, 90000));
  });

  test('a higher target never gives lower quality', () {
    final src = picture(400, 400);
    var last = 0;
    for (final t in [25000, 40000, 60000, 90000]) {
      final q = run(src, 400, 400, const KbWindow(20, 100), target: t).quality;
      expect(q, greaterThanOrEqualTo(last));
      last = q;
    }
  });

  test('padding leaves every pixel unchanged', () {
    final small = run(flat(140, 60), 140, 60, const KbWindow(0, 20));
    final padded = run(flat(140, 60), 140, 60, const KbWindow(10, 20));
    expect(small.bytes.length, lessThan(10240));
    expect(padded.padded, isTrue);
    expect(
      img.decodeJpg(padded.bytes)!.getBytes(),
      img.decodeJpg(small.bytes)!.getBytes(),
    );
  });

  test('padding larger than one JPEG segment works', () {
    final r = run(flat(100, 100), 100, 100, const KbWindow(150, 200));
    expect(r.fits, isTrue);
    expect(img.decodeJpg(r.bytes), isNotNull);
  });

  test('reports failure instead of returning a wrong file as good', () {
    final r = run(
      picture(1000, 1000, noise: 200),
      1000,
      1000,
      const KbWindow(2, 5),
    );
    expect(r.fits, isFalse);
    expect(r.bytes.length, greaterThan(5000));
  });

  test('a rule narrower than the KB difference still resolves', () {
    const win = KbWindow(49, 50);
    expect(win.minBytes, lessThan(win.maxBytes));
    expect(
      win.contains(run(flat(300, 300), 300, 300, win).bytes.length),
      isTrue,
    );
  });

  test('writes the DPI tag', () {
    final b = run(
      picture(200, 230),
      200,
      230,
      const KbWindow(20, 50),
      dpi: 200,
    ).bytes;
    expect(b[13], 1);
    expect(b[14] << 8 | b[15], 200);
    expect(b[16] << 8 | b[17], 200);
  });

  test('is deterministic', () {
    final s = picture(200, 230);
    expect(
      run(s, 200, 230, const KbWindow(20, 50)).bytes,
      run(s, 200, 230, const KbWindow(20, 50)).bytes,
    );
  });

  test('PNG is padded up and stays readable', () {
    final r = run(
      flat(200, 100),
      200,
      100,
      const KbWindow(10, 50),
      format: OutputFormat.png,
    );
    expect(r.fits, isTrue);
    expect(img.decodePng(r.bytes)!.width, 200);
  });

  group('signature cleaner', () {
    /// Yellow paper under a strong shadow, with a grey-blue pen line.
    Uint8List paper({bool ink = true}) {
      const w = 300, h = 100;
      final o = Uint8List(w * h * 4);
      for (var y = 0, i = 0; y < h; y++) {
        for (var x = 0; x < w; x++, i += 4) {
          final light = 1 - .45 * x / w;
          final on =
              ink &&
              x > 30 &&
              x < 270 &&
              (y - 50 - 25 * math.sin(x / 18)).abs() < 2.5;
          final p = on ? [70, 75, 120] : [235, 222, 180];
          for (var c = 0; c < 3; c++) {
            o[i + c] = (p[c] * light).round();
          }
          o[i + 3] = 255;
        }
      }
      return o;
    }

    test('makes shadowed paper pure white and ink dark', () {
      final src = paper();
      final r = cleanSignature(src, 300, 100, .5);
      int at(int x, int y) => r.rgba[(y * 300 + x) * 4];
      expect(at(5, 5), 255);
      expect(at(295, 5), 255, reason: 'the shadowed side is white too');
      final x = 260, y = (50 + 25 * math.sin(260 / 18)).round();
      expect(at(x, y), lessThan(90));
      expect(r.coverage, inInclusiveRange(.01, .2));
    });

    test('blank paper reports almost no ink', () {
      expect(
        cleanSignature(paper(ink: false), 300, 100, .5).coverage,
        lessThan(minInk),
      );
    });

    test('darker keeps at least as much ink as lighter', () {
      final s = paper();
      expect(
        cleanSignature(s, 300, 100, 1).coverage,
        greaterThanOrEqualTo(cleanSignature(s, 300, 100, 0).coverage),
      );
    });
  });
}
