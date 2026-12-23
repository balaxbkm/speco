import 'dart:isolate';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:image/image.dart' as img;
import 'package:pdf/pdf.dart';
// Not exported by the package, and needed to pad a PDF without visible content.
// ignore: implementation_imports
import 'package:pdf/src/pdf/obj/object_stream.dart';
import 'package:pdf/widgets.dart' as pw;

import '../domain/pdf_job.dart';

class PdfBuilderService {
  const PdfBuilderService();

  Future<PdfResult> build(PdfJob job) => Isolate.run(() => buildPdf(job));
}

const _dpiSteps = [200, 150, 120, 100, 80, 60];
const _marginMm = 5.0;

/// Shares the KB limit between pages, then hands unused room to the pages
/// that need it.
Future<PdfResult> buildPdf(PdfJob job) async {
  if (job.pages.isEmpty) throw ArgumentError('A PDF needs at least one page');
  final n = job.pages.length;
  final window = job.window;
  // Dictionaries and the cross-reference table around the images.
  final overhead = 1500 + n * 900;
  final budget = window.defaultTarget - overhead;

  final fits = <_Fit>[];
  for (final p in job.pages) {
    fits.add(_fitPage(_Page.open(p, job), budget ~/ n));
  }
  final used = fits.fold(0, (s, f) => s + f.jpeg.length);
  final hungry = [
    for (var i = 0; i < n; i++)
      if (!fits[i].maxed) i,
  ];
  final spare = budget - used;
  if (hungry.isNotEmpty && spare > budget ~/ 20) {
    for (final i in hungry) {
      fits[i] = _fitPage(
        _Page.open(job.pages[i], job),
        fits[i].jpeg.length + spare ~/ hungry.length,
      );
    }
  }

  var bytes = await _assemble(job, fits, 0);
  final short = window.minBytes - bytes.length;
  if (short > 0) {
    final room = (window.maxBytes - window.minBytes) ~/ 10;
    bytes = await _assemble(job, fits, short + math.min(room, 4096));
  }
  return PdfResult(
    bytes: bytes,
    previews: [for (final f in fits) f.jpeg],
    lowestDpi: fits.map((f) => f.dpi).reduce(math.min),
    fits: window.contains(bytes.length),
    padded: short > 0,
  );
}

class _Fit {
  const _Fit(this.jpeg, this.dpi, this.maxed);
  final Uint8List jpeg;
  final int dpi;

  /// Already at the best quality we offer, so more room would not help.
  final bool maxed;
}

class _Page {
  _Page(this.image, this.widthIn, this.heightIn);
  final img.Image image;

  /// Size on paper in inches.
  final double widthIn, heightIn;

  factory _Page.open(PdfPageItem p, PdfJob job) {
    var image = img.decodeJpg(p.jpeg)!;
    if (p.turns % 4 != 0) {
      image = img.copyRotate(image, angle: 90 * (p.turns % 4));
    }
    final w = (job.pageSize.widthMm - 2 * _marginMm) / 25.4;
    final h = (job.pageSize.heightMm - 2 * _marginMm) / 25.4;
    final s = math.min(w / image.width, h / image.height);
    return _Page(image, image.width * s, image.height * s);
  }

  /// Never enlarges, since that adds bytes without adding detail.
  img.Image at(int dpi) {
    final w = (widthIn * dpi).round();
    return w >= image.width
        ? image
        : img.copyResize(
            image,
            width: math.max(w, 16),
            height: math.max((heightIn * dpi).round(), 16),
            interpolation: img.Interpolation.average,
          );
  }

  int realDpi(img.Image i) => (i.width / widthIn).round();
}

/// Prefers sharp text: drops resolution only when quality 50 does not fit.
_Fit _fitPage(_Page page, int budget) {
  for (final dpi in _dpiSteps) {
    final image = page.at(dpi);
    final last = dpi == _dpiSteps.last;
    Uint8List at(int q) =>
        img.JpegEncoder(quality: q)
            .encode(image, chroma: img.JpegChroma.yuv420);
    final mid = at(50);
    if (mid.length > budget && !last) continue;
    var best = mid, lo = 51, hi = 92, top = 50;
    if (mid.length > budget) {
      best = at(8);
      top = 8;
      lo = 9;
      hi = 49;
    }
    while (hi - lo > 1) {
      final q = (lo + hi + 1) >> 1;
      final b = at(q);
      if (b.length <= budget) {
        best = b;
        top = q;
        lo = q;
      } else {
        hi = q - 1;
      }
    }
    return _Fit(best, page.realDpi(image), dpi == _dpiSteps.first && top >= 90);
  }
  throw StateError('unreachable');
}

Future<Uint8List> _assemble(PdfJob job, List<_Fit> fits, int padding) {
  final doc = pw.Document();
  const margin = _marginMm * PdfPageFormat.mm;
  final format = PdfPageFormat(
    job.pageSize.widthMm * PdfPageFormat.mm,
    job.pageSize.heightMm * PdfPageFormat.mm,
    marginAll: margin,
  );
  for (final f in fits) {
    final image = pw.MemoryImage(f.jpeg);
    doc.addPage(
      pw.Page(
        pageFormat: format,
        build: (_) => pw.Center(child: pw.Image(image)),
      ),
    );
  }
  if (padding > 0) {
    // An object no page refers to. Random bytes stay the same size when
    // compressed, so the final size is predictable.
    final r = math.Random(7);
    PdfObjectStream(doc.document, isBinary: true).buf.putBytes(
      Uint8List.fromList(List.generate(padding, (_) => r.nextInt(256))),
    );
  }
  return doc.save();
}
