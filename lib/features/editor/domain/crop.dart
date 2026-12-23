import 'dart:math' as math;
import 'dart:ui';

/// Where the fixed frame sits on the image.
///
/// The frame may never leave the image, so the output has no empty corners.
class Crop {
  const Crop({
    this.zoom = 1,
    this.center = const Offset(.5, .5),
    this.turns = 0,
    this.tilt = 0,
  });

  static const maxZoom = 6.0, maxTilt = 15.0;

  /// 1 shows as much as fits.
  final double zoom;

  /// Frame centre as a fraction of the image.
  final Offset center;
  final int turns;

  /// Straightening in degrees.
  final double tilt;

  bool get isDefault =>
      zoom == 1 && center == const Offset(.5, .5) && turns == 0 && tilt == 0;

  double get angle => turns * math.pi / 2 + tilt * math.pi / 180;

  Crop copyWith({double? zoom, Offset? center, int? turns, double? tilt}) =>
      Crop(
        zoom: zoom ?? this.zoom,
        center: center ?? this.center,
        turns: turns ?? this.turns,
        tilt: tilt ?? this.tilt,
      );

  /// Frame height in image pixels.
  double frameHeight(Size image, double aspect) =>
      _largest(image, aspect) / zoom;

  double _largest(Size image, double aspect) {
    final c = math.cos(angle).abs(), s = math.sin(angle).abs();
    return math.min(
      image.width / (aspect * c + s),
      image.height / (aspect * s + c),
    );
  }

  /// Keeps zoom and position legal for this image and frame.
  Crop fitted(Size image, double aspect) {
    final z = zoom.clamp(1.0, maxZoom), t = tilt.clamp(-maxTilt, maxTilt);
    final next = copyWith(zoom: z, tilt: t, turns: turns % 4);
    final h = next.frameHeight(image, aspect), w = h * aspect;
    final c = math.cos(next.angle).abs(), s = math.sin(next.angle).abs();
    final mx = math.min((w * c + h * s) / 2 / image.width, .5);
    final my = math.min((w * s + h * c) / 2 / image.height, .5);
    return next.copyWith(
      center: Offset(center.dx.clamp(mx, 1 - mx), center.dy.clamp(my, 1 - my)),
    );
  }

  /// Moves the image by [delta] frame-heights on screen.
  Crop panned(Offset delta, Size image, double aspect) {
    final h = frameHeight(image, aspect);
    final c = math.cos(-angle), s = math.sin(-angle);
    final d = Offset(delta.dx * c - delta.dy * s, delta.dx * s + delta.dy * c);
    return copyWith(
      center: Offset(
        center.dx - d.dx * h / image.width,
        center.dy - d.dy * h / image.height,
      ),
    ).fitted(image, aspect);
  }

  /// Draws [image] so the crop fills [frame]. The preview and the output use
  /// this same code, so what you see is what is saved.
  void paint(Canvas canvas, Image image, Rect frame) {
    final size = Size(image.width.toDouble(), image.height.toDouble());
    final scale = frame.height / frameHeight(size, frame.width / frame.height);
    canvas
      ..save()
      ..translate(frame.center.dx, frame.center.dy)
      ..scale(scale)
      ..rotate(angle)
      ..translate(-center.dx * size.width, -center.dy * size.height)
      ..drawImage(
        image,
        Offset.zero,
        Paint()
          ..isAntiAlias = true
          ..filterQuality = scale < 1
              ? FilterQuality.medium
              : FilterQuality.high,
      )
      ..restore();
  }

  @override
  bool operator ==(Object other) =>
      other is Crop &&
      other.zoom == zoom &&
      other.center == center &&
      other.turns == turns &&
      other.tilt == tilt;
  @override
  int get hashCode => Object.hash(zoom, center, turns, tilt);
}
