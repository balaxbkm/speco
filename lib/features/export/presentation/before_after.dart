import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';

import '../../../core/theme/speco_theme.dart';
import '../../../core/utils/format.dart';

/// Drag to compare. "After" is the finished file itself.
class BeforeAfterSlider extends StatefulWidget {
  const BeforeAfterSlider({
    super.key,
    required this.before,
    required this.after,
    required this.aspect,
  });
  final ui.Image? before;
  final Uint8List after;
  final double aspect;
  @override
  State<BeforeAfterSlider> createState() => _BeforeAfterSliderState();
}

class _BeforeAfterSliderState extends State<BeforeAfterSlider> {
  double _at = .5;

  void _set(double v) => setState(() => _at = v.clamp(0.0, 1.0));

  @override
  Widget build(BuildContext context) {
    final c = context.colors, l = context.l10n;
    final after = Image.memory(
      widget.after,
      fit: BoxFit.fill,
      gaplessPlayback: true,
      filterQuality: FilterQuality.medium,
      excludeFromSemantics: true,
    );
    return DecoratedBox(
      position: DecorationPosition.foreground,
      decoration: BoxDecoration(
        border: Border.all(color: c.hairline),
        borderRadius: BorderRadius.circular(Corner.card),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(Corner.card),
        child: Container(
          height: widget.aspect > 2 ? 150 : 216,
          color: c.container,
          alignment: Alignment.center,
          child: AspectRatio(
            aspectRatio: widget.aspect,
            child: widget.before == null
                ? after
                : LayoutBuilder(
                    builder: (context, box) {
                      final x = box.maxWidth * _at;
                      return Semantics(
                        slider: true,
                        label: l.compare,
                        value: '${(_at * 100).round()}%',
                        onIncrease: () => _set(_at + .1),
                        onDecrease: () => _set(_at - .1),
                        increasedValue:
                            '${((_at + .1).clamp(0, 1) * 100).round()}%',
                        decreasedValue:
                            '${((_at - .1).clamp(0, 1) * 100).round()}%',
                        child: GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onHorizontalDragUpdate: (d) =>
                              _set(d.localPosition.dx / box.maxWidth),
                          onTapDown: (d) =>
                              _set(d.localPosition.dx / box.maxWidth),
                          child: Stack(
                            clipBehavior: Clip.none,
                            fit: StackFit.expand,
                            children: [
                              after,
                              ClipRect(
                                clipper: _Left(_at),
                                child: RawImage(
                                  image: widget.before,
                                  fit: BoxFit.fill,
                                  filterQuality: FilterQuality.medium,
                                ),
                              ),
                              Positioned(
                                left: x - 1,
                                top: 0,
                                bottom: 0,
                                child: Container(width: 2, color: Colors.white),
                              ),
                              Positioned(
                                left: x - 20,
                                top: box.maxHeight * .7 - 20,
                                child: Container(
                                  width: 40,
                                  height: 40,
                                  decoration: const BoxDecoration(
                                    color: Colors.white,
                                    shape: BoxShape.circle,
                                    boxShadow: [
                                      BoxShadow(
                                        blurRadius: 4,
                                        color: Color(0x40000000),
                                      ),
                                    ],
                                  ),
                                  child: CustomPaint(painter: _Arrows()),
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ),
      ),
    );
  }
}

class _Left extends CustomClipper<Rect> {
  _Left(this.at);
  final double at;
  @override
  Rect getClip(Size s) => Rect.fromLTWH(0, 0, s.width * at, s.height);
  @override
  bool shouldReclip(_Left o) => o.at != at;
}

class _Arrows extends CustomPainter {
  @override
  void paint(Canvas canvas, Size s) {
    final p = Paint()
      ..color = const Color(0xFF1F2A24)
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    final c = s.center(Offset.zero);
    for (final d in [-1, 1]) {
      canvas.drawPath(
        Path()
          ..moveTo(c.dx + 4 * d, c.dy - 5)
          ..lineTo(c.dx + 9 * d, c.dy)
          ..lineTo(c.dx + 4 * d, c.dy + 5),
        p,
      );
    }
  }

  @override
  bool shouldRepaint(_Arrows o) => false;
}
