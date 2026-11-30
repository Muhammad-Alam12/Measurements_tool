import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Round dial showing a rotating horizon line for one tilt axis.
class TiltDial extends StatelessWidget {
  const TiltDial({
    super.key,
    required this.angle,
    required this.label,
    required this.color,
  });

  final double angle;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return AspectRatio(
      aspectRatio: 1,
      child: CustomPaint(
        painter: _DialPainter(
          angle,
          color,
          scheme.onSurface,
          scheme.surfaceContainerHighest,
        ),
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(label, style: Theme.of(context).textTheme.labelLarge),
              Text(
                '${angle.toStringAsFixed(1)}°',
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DialPainter extends CustomPainter {
  _DialPainter(this.angle, this.color, this.fg, this.bg);
  final double angle;
  final Color color;
  final Color fg;
  final Color bg;

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final r = size.shortestSide / 2 - 4;
    canvas.drawCircle(c, r, Paint()..color = bg);
    final tick = Paint()..color = fg.withValues(alpha: 0.6);
    for (var d = 0; d < 360; d += 5) {
      final a = d * math.pi / 180;
      final len = d % 45 == 0 ? 12.0 : 5.0;
      tick.strokeWidth = d % 45 == 0 ? 2 : 1;
      final dir = Offset(math.cos(a), math.sin(a));
      canvas.drawLine(c + dir * r, c + dir * (r - len), tick);
    }
    canvas.save();
    canvas.translate(c.dx, c.dy);
    canvas.rotate(-angle * math.pi / 180);
    canvas.clipPath(
      Path()..addOval(Rect.fromCircle(center: Offset.zero, radius: r - 14)),
    );
    canvas.drawRect(
      Rect.fromLTRB(-r, 0, r, r),
      Paint()..color = color.withValues(alpha: 0.25),
    );
    canvas.drawLine(
      Offset(-r, 0),
      Offset(r, 0),
      Paint()
        ..color = color
        ..strokeWidth = 3,
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(_DialPainter old) =>
      old.angle != angle || old.color != color || old.bg != bg;
}
