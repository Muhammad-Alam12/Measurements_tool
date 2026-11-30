import 'dart:math' as math;

import 'package:flutter/material.dart';

/// 240° sweep speedometer gauge.
class SpeedGauge extends StatelessWidget {
  const SpeedGauge({
    super.key,
    required this.value,
    required this.max,
    required this.unit,
  });

  final double value;
  final double max;
  final String unit;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return AspectRatio(
      aspectRatio: 1.15,
      child: Stack(
        alignment: Alignment.center,
        children: [
          CustomPaint(
            size: Size.infinite,
            painter: _GaugePainter(
              value,
              max,
              scheme.primary,
              scheme.onSurface,
              scheme.surfaceContainerHighest,
            ),
          ),
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                value.toStringAsFixed(value < 10 ? 1 : 0),
                style: Theme.of(context).textTheme.displayLarge?.copyWith(
                  fontWeight: FontWeight.w800,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
              Text(unit, style: Theme.of(context).textTheme.titleMedium),
            ],
          ),
        ],
      ),
    );
  }
}

class _GaugePainter extends CustomPainter {
  _GaugePainter(this.value, this.max, this.accent, this.fg, this.track);
  final double value;
  final double max;
  final Color accent;
  final Color fg;
  final Color track;

  static const start = 150 * math.pi / 180;
  static const sweep = 240 * math.pi / 180;

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final r = size.shortestSide / 2 - 14;
    final rect = Rect.fromCircle(center: c, radius: r);
    canvas.drawArc(
      rect,
      start,
      sweep,
      false,
      Paint()
        ..color = track
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeWidth = 18,
    );
    final frac = (value / max).clamp(0.0, 1.0);
    canvas.drawArc(
      rect,
      start,
      sweep * frac,
      false,
      Paint()
        ..shader = SweepGradient(
          startAngle: start,
          endAngle: start + sweep,
          colors: [
            accent.withValues(alpha: 0.6),
            accent,
            const Color(0xFFE5484D),
          ],
          transform: const GradientRotation(0),
        ).createShader(rect)
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeWidth = 18,
    );
    final step = max / 10;
    for (var i = 0; i <= 10; i++) {
      final a = start + sweep * i / 10;
      final dir = Offset(math.cos(a), math.sin(a));
      final tp = TextPainter(
        text: TextSpan(
          text: (step * i).toStringAsFixed(0),
          style: TextStyle(fontSize: 11, color: fg.withValues(alpha: 0.7)),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(
        canvas,
        c + dir * (r - 32) - Offset(tp.width / 2, tp.height / 2),
      );
    }
  }

  @override
  bool shouldRepaint(_GaugePainter old) =>
      old.value != value || old.max != max || old.accent != accent;
}
