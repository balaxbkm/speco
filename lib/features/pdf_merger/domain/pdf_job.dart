import 'dart:typed_data';

import '../../presets/domain/exam_preset.dart';

/// One page. [jpeg] is a high-quality working copy, already rotated by the
/// camera's own orientation tag.
class PdfPageItem {
  const PdfPageItem({
    required this.id,
    required this.jpeg,
    required this.file,
    required this.fileBytes,
    this.turns = 0,
  });

  /// [file] is shared by all pages that came from the same picked file, and
  /// [fileBytes] is the size of that whole file.
  final int id, file, fileBytes;
  final Uint8List jpeg;

  /// Clockwise quarter turns chosen by the user.
  final int turns;

  PdfPageItem rotated() => PdfPageItem(
    id: id,
    jpeg: jpeg,
    file: file,
    fileBytes: fileBytes,
    turns: (turns + 1) % 4,
  );
}

class PdfJob {
  const PdfJob({
    required this.pages,
    required this.window,
    this.pageSize = PdfPageSize.a4,
  });
  final List<PdfPageItem> pages;
  final KbWindow window;
  final PdfPageSize pageSize;
}

class PdfResult {
  const PdfResult({
    required this.bytes,
    required this.previews,
    required this.lowestDpi,
    required this.fits,
    required this.padded,
  });
  final Uint8List bytes;

  /// The exact page images inside the PDF, for the preview.
  final List<Uint8List> previews;
  final int lowestDpi;
  final bool fits, padded;

  /// Below about 100 DPI, small print becomes hard to read.
  bool get hardToRead => lowestDpi < 100;
}
