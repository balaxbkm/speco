import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/speco_colors.dart';
import '../../../core/utils/format.dart';
import '../application/editor_controller.dart';

/// Fixed frame with the image moving beneath it.
class CropStage extends ConsumerStatefulWidget {
  const CropStage({super.key, required this.height});
  final double height;
  @override
  ConsumerState<CropStage> createState() => _CropStageState();
}

class _CropStageState extends ConsumerState<CropStage> {
  double _zoom0 = 1;
  bool _moving = false, _original = false;

  @override
  Widget build(BuildContext context) {
    final s = ref.watch(editorProvider)!;
    final editor = ref.read(editorProvider.notifier);
    return SizedBox(
      height: widget.height,
      width: double.infinity,
      child: LayoutBuilder(
        builder: (context, box) {
          final area = box.biggest;
          final maxW = area.width - 40, maxH = area.height - 40;
          final h = math.min(maxH, maxW / s.aspect);
          final frame = Rect.fromCenter(
            center: area.center(Offset.zero),
            width: h * s.aspect,
            height: h,
          );
          final showClean =
              s.clean && s.cleanPreview != null && !_original && !_moving;
          return Semantics(
            label: context.l10n.adjust,
            image: true,
            child: GestureDetector(
              onScaleStart: (_) {
                _zoom0 = s.crop.zoom;
                setState(() => _moving = true);
              },
              onScaleUpdate: (d) {
                editor.pan(d.focalPointDelta / frame.height);
                if (d.pointerCount > 1) {
                  editor.setCrop(
                    ref
                        .read(editorProvider)!
                        .crop
                        .copyWith(zoom: _zoom0 * d.scale),
                  );
                }
              },
              onScaleEnd: (_) => setState(() => _moving = false),
              onLongPressStart: s.clean
                  ? (_) => setState(() => _original = true)
                  : null,
              onLongPressEnd: s.clean
                  ? (_) => setState(() => _original = false)
                  : null,
              child: ClipRect(
                child: CustomPaint(
                  painter: _StagePainter(s, frame, _moving, showClean),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _StagePainter extends CustomPainter {
  _StagePainter(this.s, this.frame, this.moving, this.showClean);
  final EditorState s;
  final Rect frame;
  final bool moving, showClean;

  @override
  void paint(Canvas canvas, Size size) {
    final all = Offset.zero & size;
    canvas.drawRect(all, Paint()..color = SpecoColors.stage);
    if (showClean) {
      final i = s.cleanPreview!;
      canvas.drawImageRect(
        i,
        Rect.fromLTWH(0, 0, i.width.toDouble(), i.height.toDouble()),
        frame,
        Paint()..filterQuality = FilterQuality.medium,
      );
    } else {
      s.crop.paint(canvas, s.source.image, frame);
      canvas.drawPath(
        Path.combine(
          PathOperation.difference,
          Path()..addRect(all),
          Path()..addRect(frame),
        ),
        Paint()..color = const Color(0x990D1210),
      );
      s.stamp?.paint(canvas, frame);
    }
    if (moving) {
      final thin = Paint()
        ..color = const Color(0xB3FFFFFF)
        ..strokeWidth = 1;
      for (final t in [1 / 3, 2 / 3]) {
        final x = frame.left + frame.width * t,
            y = frame.top + frame.height * t;
        canvas
          ..drawLine(Offset(x, frame.top), Offset(x, frame.bottom), thin)
          ..drawLine(Offset(frame.left, y), Offset(frame.right, y), thin);
      }
    }
    final p = Paint()
      ..color = const Color(0xFFFFFFFF)
      ..strokeWidth = 3
      ..style = PaintingStyle.stroke;
    final f = frame.inflate(1.5);
    final len = math.min(22.0, f.shortestSide / 3);
    for (final (corner, dx, dy) in [
      (f.topLeft, 1, 1),
      (f.topRight, -1, 1),
      (f.bottomLeft, 1, -1),
      (f.bottomRight, -1, -1),
    ]) {
      canvas.drawPath(
        Path()
          ..moveTo(corner.dx + len * dx, corner.dy)
          ..lineTo(corner.dx, corner.dy)
          ..lineTo(corner.dx, corner.dy + len * dy),
        p,
      );
    }
  }

  @override
  bool shouldRepaint(_StagePainter o) => true;
}
