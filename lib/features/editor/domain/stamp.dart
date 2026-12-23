import 'dart:math' as math;

import 'package:flutter/painting.dart';

/// White name-and-date band drawn inside the photo, so the pixel size stays
/// exact.
class Stamp {
  const Stamp({required this.name, required this.date});
  final String name, date;

  static const share = .16;

  Rect band(Rect frame) => Rect.fromLTRB(
    frame.left,
    frame.bottom - (frame.height * share).roundToDouble(),
    frame.right,
    frame.bottom,
  );

  /// Returns false if the name had to shrink below a readable size.
  bool paint(Canvas canvas, Rect frame) {
    final b = band(frame);
    canvas.drawRect(b, Paint()..color = const Color(0xFFFFFFFF));
    final lines = [name.trim().toUpperCase(), date.trim()]
      ..removeWhere((l) => l.isEmpty);
    if (lines.isEmpty) return true;
    final row = b.height * .88 / lines.length;
    var readable = true;
    var y = b.top + b.height * .06;
    for (final line in lines) {
      final ideal = row * .8;
      final width = b.width * .94;
      var t = _text(line, ideal);
      if (t.width > width) {
        final size = ideal * width / t.width;
        t.dispose();
        if (size < ideal * .5) readable = false;
        t = _text(line, math.max(size, 1));
      }
      t.paint(
        canvas,
        Offset(b.center.dx - t.width / 2, y + (row - t.height) / 2),
      );
      t.dispose();
      y += row;
    }
    return readable;
  }

  TextPainter _text(String s, double size) => TextPainter(
    text: TextSpan(
      text: s,
      style: TextStyle(
        fontFamily: 'Inter',
        fontSize: size,
        height: 1.1,
        fontWeight: FontWeight.w600,
        color: const Color(0xFF000000),
      ),
    ),
    textDirection: TextDirection.ltr,
    maxLines: 1,
  )..layout();
}
