import 'dart:convert';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:speco/features/pdf_merger/data/pdf_builder_service.dart';
import 'package:speco/features/pdf_merger/domain/pdf_job.dart';
import 'package:speco/features/presets/domain/exam_preset.dart';

/// A scanned page: paper grain with rows of dark text-like marks.
PdfPageItem scan(int id, {int w = 1240, int h = 1754, bool blank = false}) {
  final r = math.Random(id), i = img.Image(width: w, height: h);
  for (final p in i) {
    final text =
        !blank &&
        p.y % 28 < 14 &&
        (p.x ~/ 5 + p.y ~/ 28 * 7) % 3 != 0 &&
        r.nextInt(3) > 0;
    final v = blank ? 255 : (text ? 40 : 235) + r.nextInt(14);
    p.setRgb(v, v, v);
  }
  final b = img.encodeJpg(i, quality: 92);
  return PdfPageItem(id: id, jpeg: b, file: id, fileBytes: b.length);
}

int pages(Uint8List b) =>
    RegExp(r'/Type\s*/Page[^s]').allMatches(latin1.decode(b)).length;

void main() {
  final a = scan(1), b = scan(2), c = scan(3);

  test('three dense scans fit 50–300 KB in order', () async {
    final r = await buildPdf(
      PdfJob(pages: [a, b, c], window: const KbWindow(50, 300)),
    );
    expect(r.fits, isTrue);
    expect(r.bytes.length, inInclusiveRange(51200, 300000));
    expect(pages(r.bytes), 3);
    expect(latin1.decode(r.bytes.sublist(0, 5)), '%PDF-');
  });

  test('a blank page is filled up to the minimum', () async {
    final r = await buildPdf(
      PdfJob(pages: [scan(4, blank: true)], window: const KbWindow(50, 300)),
    );
    expect((r.fits, r.padded), (true, true));
  });

  test('blank pages give their share to dense ones', () async {
    final alone = await buildPdf(
      PdfJob(pages: [a, a], window: const KbWindow(0, 300)),
    );
    final shared = await buildPdf(
      PdfJob(pages: [a, scan(5, blank: true)], window: const KbWindow(0, 300)),
    );
    expect(
      shared.previews.first.length,
      greaterThan(alone.previews.first.length),
    );
  });

  test('an impossible limit is reported, with a legibility warning', () async {
    final r = await buildPdf(
      PdfJob(pages: [a, b, c], window: const KbWindow(0, 15)),
    );
    expect(r.fits, isFalse);
    expect(r.hardToRead, isTrue);
  });

  test('rotation turns the page image', () async {
    final r = await buildPdf(
      PdfJob(pages: [a.rotated()], window: const KbWindow(0, 300)),
    );
    final p = img.decodeJpg(r.previews.single)!;
    expect(p.width, greaterThan(p.height));
  });

  test('no pages is an error', () {
    expect(
      buildPdf(const PdfJob(pages: [], window: KbWindow(0, 300))),
      throwsArgumentError,
    );
  });
}
