import 'dart:math' as math;

import 'package:flutter/material.dart';

class ProtractorPainter extends CustomPainter {
  ProtractorPainter({
    required this.center,
    required this.radius,
    required this.full,
    required this.armA,
    required this.armB,
    required this.scaleColor,
    required this.accent,
    required this.secondary,
  });

  final Offset center;
  final double radius;
  final bool full;
  final double armA; // degrees, CCW from right
  final double armB;
  final Color scaleColor;
  final Color accent;
  final Color secondary;

  double _rad(double deg) => -deg * math.pi / 180; // canvas angles are CW

  @override
  void paint(Canvas canvas, Size size) {
    final sweepTotal = full ? 360.0 : 180.0;
    final bg = Paint()..color = accent.withValues(alpha: 0.06);
    final rect = Rect.fromCircle(center: center, radius: radius);
    canvas.drawArc(rect, 0, -sweepTotal * math.pi / 180, true, bg);

    final border = Paint()
      ..color = scaleColor.withValues(alpha: 0.8)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    canvas.drawArc(rect, 0, -sweepTotal * math.pi / 180, false, border);
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius * 0.62),
      0,
      -sweepTotal * math.pi / 180,
      false,
      border..strokeWidth = 1,
    );
    if (!full) {
      canvas.drawLine(
        center - Offset(radius, 0),
        center + Offset(radius, 0),
        border,
      );
    }

    final tick = Paint()..color = scaleColor;
    for (var d = 0; d <= sweepTotal; d++) {
      if (full && d == 360) break;
      final len = d % 10 == 0 ? 22.0 : (d % 5 == 0 ? 14.0 : 7.0);
      tick.strokeWidth = d % 10 == 0 ? 1.6 : 0.8;
      final a = _rad(d.toDouble());
      final dir = Offset(math.cos(a), math.sin(a));
      canvas.drawLine(
        center + dir * radius,
        center + dir * (radius - len),
        tick,
      );
      if (d % 10 == 0) {
        // Outer scale (0 at right) and inner reverse scale like a real protractor.
        _text(canvas, '$d', center + dir * (radius - 34), 12, scaleColor);
        if (!full) {
          _text(
            canvas,
            '${180 - d}',
            center + dir * (radius * 0.62 - 14),
            10,
            scaleColor.withValues(alpha: 0.6),
          );
        }
      }
    }

    // Swept sector between arms.
    var start = armA;
    var sweep = armB - armA;
    if (full) {
      sweep = ((sweep % 360) + 360) % 360;
      if (sweep > 180) {
        start = armB;
        sweep = 360 - sweep;
      }
    }
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius * 0.45),
      _rad(start),
      -sweep * math.pi / 180,
      true,
      Paint()..color = accent.withValues(alpha: 0.28),
    );

    for (final (deg, color) in [(armA, secondary), (armB, accent)]) {
      final a = _rad(deg);
      final end = center + Offset(math.cos(a), math.sin(a)) * (radius + 6);
      canvas.drawLine(
        center,
        end,
        Paint()
          ..color = color
          ..strokeWidth = 3
          ..strokeCap = StrokeCap.round,
      );
      canvas.drawCircle(end, 14, Paint()..color = color);
      canvas.drawCircle(end, 5, Paint()..color = Colors.white);
    }
    canvas.drawCircle(center, 6, Paint()..color = scaleColor);
  }

  void _text(Canvas canvas, String s, Offset at, double size, Color c) {
    final tp = TextPainter(
      text: TextSpan(
        text: s,
        style: TextStyle(fontSize: size, color: c, fontWeight: FontWeight.w600),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(canvas, at - Offset(tp.width / 2, tp.height / 2));
  }

  @override
  bool shouldRepaint(ProtractorPainter old) =>
      old.armA != armA ||
      old.armB != armB ||
      old.full != full ||
      old.center != center ||
      old.radius != radius ||
      old.accent != accent ||
      old.scaleColor != scaleColor;
}
