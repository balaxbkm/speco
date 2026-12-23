import 'dart:typed_data';
import 'dart:ui' as ui;

import '../../presets/domain/exam_preset.dart';

/// A finished file and everything the result screen says about it.
class ProcessedResult {
  ProcessedResult({
    required this.id,
    required this.bytes,
    required this.preset,
    required this.fileName,
    this.width = 0,
    this.height = 0,
    this.padded = false,
    this.enlarged = false,
    this.before,
    this.sourceBytes,
    this.sourceWidth,
    this.sourceHeight,
    this.pages = const [],
    int? pageCount,
    this.saved = false,
    this.counted = false,
  }) : pageCount = pageCount ?? pages.length;

  final String id;
  final Uint8List bytes;

  /// The rules this file was made for, including any edited limits.
  final ExamPreset preset;

  /// Without the extension.
  final String fileName;

  /// Read back from the finished file, not assumed.
  final int width, height;
  final bool padded, enlarged, saved;

  /// Whether this result already counted as an export.
  final bool counted;
  final ui.Image? before;
  final int? sourceBytes, sourceWidth, sourceHeight;

  /// Page pictures, for PDFs.
  final List<Uint8List> pages;

  /// History keeps a picture of the first page only.
  final int pageCount;

  SizeStatus get sizeStatus => preset.window.status(bytes.length);
  bool get sizeMatches =>
      preset.isPdf || (width == preset.width && height == preset.height);
  bool get isReady => sizeStatus.passes && sizeMatches;
  String get fullName => '$fileName.${preset.format.extension}';

  ProcessedResult copyWith({String? fileName, bool? saved, bool? counted}) =>
      ProcessedResult(
        id: id,
        bytes: bytes,
        preset: preset,
        fileName: fileName ?? this.fileName,
        width: width,
        height: height,
        padded: padded,
        enlarged: enlarged,
        before: before,
        sourceBytes: sourceBytes,
        sourceWidth: sourceWidth,
        sourceHeight: sourceHeight,
        pages: pages,
        pageCount: pageCount,
        saved: saved ?? this.saved,
        counted: counted ?? this.counted,
      );
}

/// Keeps names safe for every portal and file system.
String safeFileName(String input, {String fallback = 'Speco'}) {
  final s = input
      .trim()
      .replaceAll(RegExp(r'[\\/:*?"<>|\x00-\x1F]+'), '_')
      .replaceAll(RegExp(r'\s+'), '_')
      .replaceAll(RegExp(r'^[._]+|[._]+$'), '');
  if (s.isEmpty) return fallback;
  return String.fromCharCodes(s.runes.take(80));
}
