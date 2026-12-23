import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import '../domain/crop.dart';
import '../domain/stamp.dart';

class UnreadableImage implements Exception {
  const UnreadableImage();
}

/// A picked image, decoded at a size the phone can hold in memory.
class SourceImage {
  SourceImage({
    required this.image,
    required this.width,
    required this.height,
    required this.bytes,
  });
  final ui.Image image;

  /// Size of the original file, before any reduction.
  final int width, height, bytes;

  ui.Size get size => ui.Size(image.width.toDouble(), image.height.toDouble());
}

/// Uses the phone's own decoders, so HEIC works and rotation tags apply.
Future<SourceImage> decodeSource(Uint8List data, {int maxEdge = 3000}) async {
  try {
    final buffer = await ui.ImmutableBuffer.fromUint8List(data);
    var w = 0, h = 0;
    final codec = await ui.instantiateImageCodecWithSize(
      buffer,
      getTargetSize: (iw, ih) {
        w = iw;
        h = ih;
        final s = maxEdge / math.max(iw, ih);
        return s >= 1
            ? const ui.TargetImageSize()
            : ui.TargetImageSize(
                width: math.max(1, (iw * s).round()),
                height: math.max(1, (ih * s).round()),
              );
      },
    );
    final frame = await codec.getNextFrame();
    codec.dispose();
    return SourceImage(
      image: frame.image,
      width: w,
      height: h,
      bytes: data.length,
    );
  } catch (_) {
    throw const UnreadableImage();
  }
}

/// Draws the crop at exactly [width] × [height].
Future<({ui.Image image, bool stampReadable})> renderCrop(
  SourceImage source,
  Crop crop,
  int width,
  int height, {
  Stamp? stamp,
}) async {
  final recorder = ui.PictureRecorder();
  final frame = ui.Rect.fromLTWH(0, 0, width.toDouble(), height.toDouble());
  final canvas = ui.Canvas(recorder, frame)
    ..drawRect(frame, ui.Paint()..color = const ui.Color(0xFFFFFFFF));
  crop.paint(canvas, source.image, frame);
  final readable = stamp?.paint(canvas, frame) ?? true;
  final picture = recorder.endRecording();
  final image = await picture.toImage(width, height);
  picture.dispose();
  return (image: image, stampReadable: readable);
}

Future<Uint8List> rgbaOf(ui.Image image) async =>
    (await image.toByteData())!.buffer.asUint8List();
