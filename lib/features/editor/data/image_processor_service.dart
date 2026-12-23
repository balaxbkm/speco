import 'dart:convert';
import 'dart:isolate';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:image/image.dart' as img;

import '../../presets/domain/exam_preset.dart';

/// Below or above these shares of dark pixels, a cleaned signature is not
/// usable.
const minInk = .003, maxInk = .45;

class EncodeRequest {
  const EncodeRequest({
    required this.rgba,
    required this.width,
    required this.height,
    required this.window,
    this.targetBytes,
    this.format = OutputFormat.jpeg,
    this.dpi,
    this.cleanStrength,
  });

  /// Pixels already cropped and scaled to exactly [width] × [height].
  final Uint8List rgba;
  final int width, height;
  final KbWindow window;
  final int? targetBytes, dpi;
  final OutputFormat format;

  /// Null leaves colours alone. 0 is lightest, 1 is darkest.
  final double? cleanStrength;
}

class EncodedImage {
  const EncodedImage({
    required this.bytes,
    required this.quality,
    required this.padded,
    required this.fits,
    this.inkCoverage,
  });
  final Uint8List bytes;
  final int quality;

  /// Inert bytes were added to reach the minimum. Pixels are unchanged.
  final bool padded;
  final bool fits;
  final double? inkCoverage;

  bool get inkUnclear =>
      inkCoverage != null && (inkCoverage! < minInk || inkCoverage! > maxInk);
}

/// Runs the engine off the UI thread. Nothing here touches the network.
class ImageProcessorService {
  const ImageProcessorService();

  Future<EncodedImage> process(EncodeRequest request) =>
      Isolate.run(() => encodeToWindow(request));
}

EncodedImage encodeToWindow(EncodeRequest r) {
  var rgba = r.rgba;
  double? ink;
  if (r.cleanStrength != null) {
    final cleaned = cleanSignature(rgba, r.width, r.height, r.cleanStrength!);
    rgba = cleaned.rgba;
    ink = cleaned.coverage;
  }
  final image = _toRgb(rgba, r.width, r.height);
  final win = r.window;
  final target = (r.targetBytes ?? win.defaultTarget).clamp(
    win.minBytes,
    win.maxBytes,
  );
  final (bytes, quality) = switch (r.format) {
    OutputFormat.png => (_fitPng(image, win.maxBytes), 100),
    _ => _fitJpeg(image, win, target),
  };
  var out = bytes;
  if (r.format != OutputFormat.png && r.dpi != null) _tagDpi(out, r.dpi!);
  final short = win.minBytes - out.length;
  if (short > 0) {
    // Aim a little inside the window, without passing the maximum.
    final goal = math.min(
      win.minBytes + (win.maxBytes - win.minBytes) ~/ 10,
      win.maxBytes,
    );
    out = r.format == OutputFormat.png
        ? _padPng(out, goal)
        : _padJpeg(out, goal);
  }
  return EncodedImage(
    bytes: out,
    quality: quality,
    padded: short > 0,
    fits: win.contains(out.length),
    inkCoverage: ink,
  );
}

img.Image _toRgb(Uint8List rgba, int w, int h) {
  final rgb = Uint8List(w * h * 3);
  for (var i = 0, o = 0; i < w * h * 4; i += 4, o += 3) {
    rgb[o] = rgba[i];
    rgb[o + 1] = rgba[i + 1];
    rgb[o + 2] = rgba[i + 2];
  }
  return img.Image.fromBytes(width: w, height: h, bytes: rgb.buffer);
}

const _minQuality = 5, _maxQuality = 98;

/// Finds the highest quality at or below [target], then steps up if that
/// would miss the minimum.
(Uint8List, int) _fitJpeg(img.Image image, KbWindow win, int target) {
  (Uint8List, int) search(img.JpegChroma chroma) {
    final cache = <int, Uint8List>{};
    Uint8List at(int q) => cache[q] ??= img.JpegEncoder(
      quality: q,
    ).encode(image, chroma: chroma);

    var lo = _minQuality, hi = _maxQuality, best = _minQuality;
    while (lo <= hi) {
      final mid = (lo + hi) >> 1;
      if (at(mid).length <= target) {
        best = mid;
        lo = mid + 1;
      } else {
        hi = mid - 1;
      }
    }
    // Quality steps can jump over a narrow window. Prefer real detail to
    // padding while it still fits.
    while (at(best).length < win.minBytes &&
        best < 100 &&
        at(best + 1).length <= win.maxBytes) {
      best++;
    }
    return (at(best), best);
  }

  final full = search(img.JpegChroma.yuv444);
  if (full.$2 >= 50 && full.$1.length <= win.maxBytes) return full;
  // At low quality, halving colour detail buys visibly sharper edges.
  final half = search(img.JpegChroma.yuv420);
  final fullFits = full.$1.length <= win.maxBytes;
  return !fullFits || half.$2 > full.$2 ? half : full;
}

/// JFIF density: units at byte 13, then X and Y.
void _tagDpi(Uint8List b, int dpi) {
  if (b.length < 18 || b[2] != 0xFF || b[3] != 0xE0) return;
  b[13] = 1;
  b[14] = b[16] = dpi >> 8;
  b[15] = b[17] = dpi & 0xFF;
}

/// Inserts JPEG comment segments after the header.
Uint8List _padJpeg(Uint8List b, int goal) {
  final at = b[2] == 0xFF && b[3] == 0xE0 ? 4 + (b[4] << 8 | b[5]) : 2;
  final out = BytesBuilder()..add(Uint8List.sublistView(b, 0, at));
  var left = goal - b.length;
  while (left > 0) {
    // A segment needs four bytes of framing, so never leave a smaller rest.
    var size = math.min(left, 65537);
    if (left - size > 0 && left - size < 4) size -= 4;
    size = math.max(size, 4);
    final len = size - 2;
    out.add([0xFF, 0xFE, len >> 8, len & 0xFF]);
    out.add(Uint8List(size - 4)..fillRange(0, size - 4, 0x20));
    left -= size;
  }
  out.add(Uint8List.sublistView(b, at));
  return out.toBytes();
}

Uint8List _fitPng(img.Image image, int max) {
  var out = img.encodePng(image, level: 9);
  for (final colors in [256, 64, 16]) {
    if (out.length <= max) break;
    out = img.encodePng(
      img.quantize(image, numberOfColors: colors),
      level: 9,
    );
  }
  return out;
}

/// Adds one text chunk straight after the PNG header chunk.
Uint8List _padPng(Uint8List b, int goal) {
  const at = 33; // 8 signature bytes and a 25-byte IHDR.
  final size = math.max(goal - b.length - 12, 8);
  final body = Uint8List(4 + size)
    ..fillRange(0, 4 + size, 0x20)
    ..setAll(0, ascii.encode('tEXtComment'))
    ..[11] = 0;
  var crc = 0xFFFFFFFF;
  for (final v in body) {
    crc ^= v;
    for (var k = 0; k < 8; k++) {
      crc = crc & 1 == 1 ? (crc >> 1) ^ 0xEDB88320 : crc >> 1;
    }
  }
  final frame = ByteData(8)
    ..setUint32(0, size)
    ..setUint32(4, crc ^ 0xFFFFFFFF);
  return (BytesBuilder()
        ..add(Uint8List.sublistView(b, 0, at))
        ..add(Uint8List.sublistView(frame, 0, 4))
        ..add(body)
        ..add(Uint8List.sublistView(frame, 4, 8))
        ..add(Uint8List.sublistView(b, at)))
      .toBytes();
}

/// Turns a photo of ink on uneven, shadowed paper into dark ink on white.
///
/// Each pixel is compared with the paper brightness around it, so shadows and
/// yellow paper disappear while pen strokes stay.
({Uint8List rgba, double coverage}) cleanSignature(
  Uint8List rgba,
  int w,
  int h,
  double strength,
) {
  final n = w * h;
  final grey = Uint8List(n);
  for (var i = 0, p = 0; i < n; i++, p += 4) {
    grey[i] = (rgba[p] * 77 + rgba[p + 1] * 150 + rgba[p + 2] * 29) >> 8;
  }
  final radius = math.max(8, math.min(w, h) ~/ 6);
  final rough = _boxMean(grey, null, w, h, radius);
  // The second pass ignores ink, so thick strokes do not darken their paper.
  final isPaper = Uint8List(n);
  for (var i = 0; i < n; i++) {
    isPaper[i] = grey[i] >= rough[i] * .94 ? 1 : 0;
  }
  final paper = _boxMean(grey, isPaper, w, h, radius);

  final s = strength.clamp(0.0, 1.0);
  final white = .74 + .18 * s, black = .42 + .24 * s;
  final out = Uint8List(n * 4);
  var ink = 0;
  for (var i = 0, p = 0; i < n; i++, p += 4) {
    final ratio = grey[i] / math.max(paper[i], 1.0);
    final t = ((ratio - black) / (white - black)).clamp(0.0, 1.0);
    final v = (255 * t * t * (3 - 2 * t)).round();
    if (v < 128) ink++;
    out[p] = out[p + 1] = out[p + 2] = v;
    out[p + 3] = 255;
  }
  return (rgba: out, coverage: ink / n);
}

/// Local mean using summed-area tables, optionally only over [mask].
Float32List _boxMean(Uint8List v, Uint8List? mask, int w, int h, int r) {
  final stride = w + 1;
  final sum = Float64List(stride * (h + 1)), count = Float64List(stride * (h + 1));
  for (var y = 0; y < h; y++) {
    var a = 0.0, c = 0.0;
    for (var x = 0; x < w; x++) {
      final i = y * w + x, m = mask == null ? 1 : mask[i];
      a += v[i] * m;
      c += m;
      final o = (y + 1) * stride + x + 1;
      sum[o] = sum[o - stride] + a;
      count[o] = count[o - stride] + c;
    }
  }
  final out = Float32List(w * h);
  for (var y = 0; y < h; y++) {
    final t = math.max(0, y - r) * stride, b = math.min(h, y + r + 1) * stride;
    for (var x = 0; x < w; x++) {
      final l = math.max(0, x - r), e = math.min(w, x + r + 1);
      double box(Float64List s) => s[b + e] - s[t + e] - s[b + l] + s[t + l];
      final c = box(count);
      out[y * w + x] = c > 0 ? box(sum) / c : v[y * w + x].toDouble();
    }
  }
  return out;
}
