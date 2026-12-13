import 'dart:math' as math;

import 'package:flutter/material.dart';

/// MeasureKit's mark, drawn in code so it matches the launcher icon
/// (tool/generate_icons.py) at any size: a protractor arc with degree ticks,
/// a ruler along its base and an amber needle.
class BrandMark extends StatelessWidget {
  const BrandMark({
    super.key,
    this.size = 120,
    this.needleDegrees = 40,
    this.progress = 1,
    this.color = Colors.white,
    this.needleColor = BrandColors.amber,
  });

  final double size;

  /// Needle angle above the ruler, 0 to 90 degrees.
  final double needleDegrees;

  /// 0 to 1: how much of the arc and its ticks are drawn (for the splash).
  final double progress;
  final Color color;
  final Color needleColor;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'MeasureKit logo',
      image: true,
      child: SizedBox.square(
        dimension: size,
        child: CustomPaint(
          painter: BrandMarkPainter(
            needleDegrees: needleDegrees,
            progress: progress,
            color: color,
            needleColor: needleColor,
          ),
        ),
      ),
    );
  }
}

class BrandColors {
  BrandColors._();
  static const teal = Color(0xFF0E7C86);
  static const tealLight = Color(0xFF1496A0);
  static const tealDark = Color(0xFF064650);
  static const amber = Color(0xFFFFB300);
  static const ink = Color(0xFF063C44);
}

class BrandMarkPainter extends CustomPainter {
  BrandMarkPainter({
    required this.needleDegrees,
    required this.progress,
    required this.color,
    required this.needleColor,
  });

  final double needleDegrees;
  final double progress;
  final Color color;
  final Color needleColor;

  @override
  void paint(Canvas canvas, Size size) {
    final u = size.width / 100 * 1.1;
    final c = size.center(Offset.zero);
    final pivot = Offset(c.dx - 27 * u, c.dy + 25 * u);
    final r = 58 * u;
    final p = progress.clamp(0.0, 1.0);
    final line = Paint()
      ..color = color
      ..strokeWidth = 6.5 * u
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.butt;

    // Vertical leg and arc.
    canvas.drawLine(pivot, pivot.translate(0, -r * p), line);
    canvas.drawArc(
      Rect.fromCircle(center: pivot, radius: r),
      -math.pi / 2,
      math.pi / 2 * p,
      false,
      line,
    );

    // Degree ticks.
    for (var deg = 0; deg <= 90; deg += 10) {
      if ((90 - deg) / 90 > p + 1e-9) continue;
      final a = deg * math.pi / 180;
      final long = deg % 30 == 0;
      final r1 = r - 3.25 * u;
      final r2 = r1 - (long ? 11 : 6.5) * u;
      canvas.drawLine(
        pivot + Offset(r1 * math.cos(a), -r1 * math.sin(a)),
        pivot + Offset(r2 * math.cos(a), -r2 * math.sin(a)),
        Paint()
          ..color = color
          ..strokeWidth = (long ? 3.6 : 2.6) * u,
      );
    }

    // Ruler along the base.
    final ruler = RRect.fromLTRBR(
      pivot.dx - 4 * u,
      pivot.dy - 1 * u,
      pivot.dx + r + 6 * u,
      pivot.dy + 11 * u,
      Radius.circular(3 * u),
    );
    canvas.drawRRect(ruler, Paint()..color = color);
    final tick = Paint()
      ..color = BrandColors.ink
      ..strokeWidth = 1.8 * u;
    for (var i = 0; i <= 12; i++) {
      final x = pivot.dx + 2 * u + i * (r / 12.5);
      final h = (i % 4 == 0 ? 7 : 4) * u;
      final y = pivot.dy + 9.5 * u;
      canvas.drawLine(Offset(x, y), Offset(x, y - h), tick);
    }

    // Needle.
    final a = needleDegrees.clamp(0, 90) * math.pi / 180;
    final nl = r - 15 * u;
    final tip = pivot + Offset(nl * math.cos(a), -nl * math.sin(a));
    final needle = Paint()
      ..color = needleColor
      ..strokeWidth = 6 * u
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(pivot, tip, needle);
    canvas.drawCircle(tip, 5.5 * u, Paint()..color = needleColor);
    canvas.drawCircle(pivot, 8 * u, Paint()..color = needleColor);
    canvas.drawCircle(pivot, 3.4 * u, Paint()..color = BrandColors.ink);
  }

  @override
  bool shouldRepaint(BrandMarkPainter old) =>
      old.needleDegrees != needleDegrees ||
      old.progress != progress ||
      old.color != color ||
      old.needleColor != needleColor;
}
