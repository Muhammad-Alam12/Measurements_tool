import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Semi-circular gauge 0..130 dB with green→red zones.
class DbGauge extends StatelessWidget {
  const DbGauge({super.key, required this.value, this.max = 130});

  final double value;
  final double max;

  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      aspectRatio: 1.7,
      child: CustomPaint(
        painter: _GaugePainter(
          value,
          max,
          Theme.of(context).colorScheme.onSurface,
        ),
      ),
    );
  }
}

class _GaugePainter extends CustomPainter {
  _GaugePainter(this.value, this.max, this.fg);
  final double value;
  final double max;
  final Color fg;

  @override
  void paint(Canvas canvas, Size size) {
    final c = Offset(size.width / 2, size.height - 8);
    final r = math.min(size.width / 2, size.height) - 16;
    final rect = Rect.fromCircle(center: c, radius: r);
    const zones = [
      (0.0, 50.0, Color(0xFF2EB872)),
      (50.0, 70.0, Color(0xFF9CCC65)),
      (70.0, 85.0, Color(0xFFF5A524)),
      (85.0, 130.0, Color(0xFFE5484D)),
    ];
    for (final (a, b, col) in zones) {
      canvas.drawArc(
        rect,
        math.pi + math.pi * a / max,
        math.pi * (b - a) / max,
        false,
        Paint()
          ..color = col
          ..style = PaintingStyle.stroke
          ..strokeWidth = 18,
      );
    }
    for (var d = 0; d <= max; d += 10) {
      final a = math.pi + math.pi * d / max;
      final dir = Offset(math.cos(a), math.sin(a));
      canvas.drawLine(
        c + dir * (r - 14),
        c + dir * (r - 24),
        Paint()
          ..color = fg.withValues(alpha: 0.6)
          ..strokeWidth = 1.5,
      );
      if (d % 20 == 0) {
        final tp = TextPainter(
          text: TextSpan(
            text: '$d',
            style: TextStyle(fontSize: 10, color: fg.withValues(alpha: 0.7)),
          ),
          textDirection: TextDirection.ltr,
        )..layout();
        tp.paint(
          canvas,
          c + dir * (r - 36) - Offset(tp.width / 2, tp.height / 2),
        );
      }
    }
    final a = math.pi + math.pi * (value.clamp(0, max) / max);
    canvas.drawLine(
      c,
      c + Offset(math.cos(a), math.sin(a)) * (r - 6),
      Paint()
        ..color = fg
        ..strokeWidth = 4
        ..strokeCap = StrokeCap.round,
    );
    canvas.drawCircle(c, 8, Paint()..color = fg);
  }

  @override
  bool shouldRepaint(_GaugePainter old) => old.value != value || old.fg != fg;
}
