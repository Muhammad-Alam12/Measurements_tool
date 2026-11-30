import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Draws two arms from a vertex, the swept arc and drag knobs.
class AngleOverlayPainter extends CustomPainter {
  AngleOverlayPainter({
    required this.vertex,
    required this.armA,
    required this.armB,
    required this.color,
  });

  final Offset vertex; // pixels
  final Offset armA;
  final Offset armB;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final shadow = Paint()
      ..color = Colors.black.withValues(alpha: 0.5)
      ..strokeWidth = 5
      ..strokeCap = StrokeCap.round;
    final line = Paint()
      ..color = color
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round;

    // Extend arms across the whole view for easier alignment.
    for (final end in [armA, armB]) {
      final dir = end - vertex;
      if (dir.distance == 0) continue;
      final far = vertex + dir / dir.distance * size.longestSide * 2;
      canvas.drawLine(
        vertex,
        far,
        Paint()
          ..color = color.withValues(alpha: 0.35)
          ..strokeWidth = 1.2,
      );
      canvas.drawLine(vertex, end, shadow);
      canvas.drawLine(vertex, end, line);
    }

    // Arc for the inner angle.
    final a1 = math.atan2(armA.dy - vertex.dy, armA.dx - vertex.dx);
    final a2 = math.atan2(armB.dy - vertex.dy, armB.dx - vertex.dx);
    var sweep = a2 - a1;
    while (sweep > math.pi) {
      sweep -= 2 * math.pi;
    }
    while (sweep < -math.pi) {
      sweep += 2 * math.pi;
    }
    final r = math.min(
      60.0,
      math.min((armA - vertex).distance, (armB - vertex).distance) * 0.6,
    );
    final rect = Rect.fromCircle(center: vertex, radius: r);
    canvas.drawArc(
      rect,
      a1,
      sweep,
      true,
      Paint()..color = color.withValues(alpha: 0.25),
    );
    canvas.drawArc(
      rect,
      a1,
      sweep,
      false,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2,
    );

    // Knobs.
    for (final (p, big) in [(vertex, true), (armA, false), (armB, false)]) {
      canvas.drawCircle(
        p,
        big ? 16 : 14,
        Paint()..color = Colors.black.withValues(alpha: 0.35),
      );
      canvas.drawCircle(p, big ? 13 : 11, Paint()..color = Colors.white);
      canvas.drawCircle(p, big ? 8 : 6, Paint()..color = color);
    }
  }

  @override
  bool shouldRepaint(AngleOverlayPainter old) =>
      old.vertex != vertex ||
      old.armA != armA ||
      old.armB != armB ||
      old.color != color;
}
