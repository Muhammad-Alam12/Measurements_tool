import 'dart:math' as math;

import 'package:flutter/material.dart';

/// A ramp illustration whose incline matches the measured slope.
class SlopeGraphic extends StatelessWidget {
  const SlopeGraphic({super.key, required this.degrees, required this.color});

  final double degrees;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _SlopePainter(
        degrees,
        color,
        Theme.of(context).colorScheme.onSurfaceVariant,
      ),
      size: const Size(double.infinity, 140),
    );
  }
}

class _SlopePainter extends CustomPainter {
  _SlopePainter(this.degrees, this.color, this.muted);
  final double degrees;
  final Color color;
  final Color muted;

  @override
  void paint(Canvas canvas, Size size) {
    final base = size.height - 10;
    final left = 24.0;
    final right = size.width - 24;
    final rise = math.min(
      math.tan(degrees.clamp(0, 80) * math.pi / 180) * (right - left),
      base - 10,
    );
    final path = Path()
      ..moveTo(left, base)
      ..lineTo(right, base)
      ..lineTo(right, base - rise)
      ..close();
    canvas.drawPath(path, Paint()..color = color.withValues(alpha: 0.25));
    canvas.drawLine(
      Offset(left, base),
      Offset(right, base - rise),
      Paint()
        ..color = color
        ..strokeWidth = 3,
    );
    canvas.drawLine(
      Offset(left, base),
      Offset(right, base),
      Paint()
        ..color = muted
        ..strokeWidth = 1.5,
    );
    canvas.drawArc(
      Rect.fromCircle(center: Offset(left, base), radius: 46),
      0,
      -math.atan2(rise, right - left),
      false,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2,
    );
  }

  @override
  bool shouldRepaint(_SlopePainter old) =>
      old.degrees != degrees || old.color != color;
}
