import 'dart:math' as math;

import 'package:flutter/material.dart';

/// A plumb line hanging from the top centre along true gravity.
class PlumbPainter extends CustomPainter {
  PlumbPainter({
    required this.deviation,
    required this.color,
    required this.guide,
    this.overCamera = false,
  });

  final double deviation; // degrees
  final Color color;
  final Color guide;
  final bool overCamera;

  @override
  void paint(Canvas canvas, Size size) {
    final top = Offset(size.width / 2, 12);
    final len = size.height - 80;
    // Phone's own vertical axis (reference).
    final dash = Paint()
      ..color = guide
      ..strokeWidth = 1.5;
    for (double y = top.dy; y < size.height; y += 14) {
      canvas.drawLine(Offset(top.dx, y), Offset(top.dx, y + 7), dash);
    }
    // True vertical: rotate by deviation (gravity direction on screen).
    final a = deviation * math.pi / 180;
    final bob = top + Offset(math.sin(a), math.cos(a)) * len;
    // When used over the camera, extend the true-vertical line across the frame.
    if (overCamera) {
      final far = top - Offset(math.sin(a), math.cos(a)) * size.height;
      canvas.drawLine(
        far,
        top + Offset(math.sin(a), math.cos(a)) * size.height * 2,
        Paint()
          ..color = color.withValues(alpha: 0.6)
          ..strokeWidth = 1,
      );
    }
    canvas.drawLine(
      top,
      bob,
      Paint()
        ..color = color
        ..strokeWidth = 2.5,
    );
    canvas.drawCircle(top, 6, Paint()..color = color);
    // Bob (cone shape).
    canvas.save();
    canvas.translate(bob.dx, bob.dy);
    canvas.rotate(-a);
    final cone = Path()
      ..moveTo(-16, 0)
      ..lineTo(16, 0)
      ..lineTo(0, 40)
      ..close();
    canvas.drawPath(cone, Paint()..color = color);
    canvas.drawRect(const Rect.fromLTWH(-6, -8, 12, 8), Paint()..color = color);
    canvas.restore();
  }

  @override
  bool shouldRepaint(PlumbPainter old) =>
      old.deviation != deviation || old.color != color;
}
