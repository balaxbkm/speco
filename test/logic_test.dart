import 'dart:io';
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:speco/core/platform/gateways.dart';
import 'package:speco/features/editor/data/image_source.dart';
import 'package:speco/features/editor/domain/crop.dart';
import 'package:speco/features/settings/presentation/settings_screen.dart';

void main() {
  test('the crop frame never leaves the image', () {
    final r = math.Random(7);
    for (var n = 0; n < 5000; n++) {
      final image = Size(
        50 + r.nextDouble() * 4000,
        50 + r.nextDouble() * 4000,
      );
      final aspect = .2 + r.nextDouble() * 4;
      var crop = Crop(
        zoom: r.nextDouble() * 8,
        center: Offset(r.nextDouble() * 2 - .5, r.nextDouble() * 2 - .5),
        turns: r.nextInt(6),
        tilt: r.nextDouble() * 40 - 20,
      ).fitted(image, aspect);
      crop = crop.panned(
        Offset(r.nextDouble() * 4 - 2, r.nextDouble() * 4 - 2),
        image,
        aspect,
      );
      final h = crop.frameHeight(image, aspect), w = h * aspect;
      final c = math.cos(-crop.angle), s = math.sin(-crop.angle);
      for (final (dx, dy) in [(-.5, -.5), (.5, -.5), (.5, .5), (-.5, .5)]) {
        final x = crop.center.dx * image.width + dx * w * c - dy * h * s;
        final y = crop.center.dy * image.height + dx * w * s + dy * h * c;
        expect(x, inInclusiveRange(-.01, image.width + .01));
        expect(y, inInclusiveRange(-.01, image.height + .01));
      }
    }
  });

  test('a phone photo with a rotation tag opens upright', () async {
    final photo = img.Image(width: 80, height: 40);
    img.fill(photo, color: img.ColorRgb8(255, 255, 255));
    // Orientation 6: the stored left edge is the top of the picture.
    img.fillRect(
      photo,
      x1: 0,
      y1: 0,
      x2: 19,
      y2: 39,
      color: img.ColorRgb8(255, 0, 0),
    );
    photo.exif.imageIfd.orientation = 6;
    final src = await decodeSource(
      Uint8List.fromList(img.encodeJpg(photo, quality: 95)),
    );
    expect((src.image.width, src.image.height), (40, 80));
    final px = (await src.image.toByteData())!;
    expect(
      px.getUint8((5 * 40 + 20) * 4 + 1),
      lessThan(60),
      reason: 'top is red',
    );
    expect(px.getUint8((70 * 40 + 20) * 4 + 1), greaterThan(200));
  });

  test('a large photo is reduced on opening', () async {
    final big = img.encodeJpg(img.Image(width: 3200, height: 1600));
    final src = await decodeSource(Uint8List.fromList(big), maxEdge: 1000);
    expect((src.image.width, src.image.height), (1000, 500));
    expect((src.width, src.height), (3200, 1600));
  });

  test('the version shown matches pubspec', () {
    expect(
      File('pubspec.yaml').readAsStringSync(),
      contains('version: $appVersion+'),
    );
  });

  test('transparent paper stays white in a merged PDF', () {
    // Android draws PDF pages on a transparent background.
    const w = 32, h = 32;
    final rgba = Uint8List(w * h * 4);
    for (var y = 0; y < h; y++) {
      for (var x = 0; x < 16; x++) {
        rgba[(y * w + x) * 4 + 3] = 255; // Black ink on the left half.
      }
    }
    final out = img.decodeJpg(encodeWorkingJpeg(rgba, w, h))!;
    expect(out.getPixel(4, 16).r, lessThan(20), reason: 'ink');
    expect(out.getPixel(28, 16).r, greaterThan(235), reason: 'paper');
    expect(rgba[3], 255, reason: 'the input is not changed');
  });
}
