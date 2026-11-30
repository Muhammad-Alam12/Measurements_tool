import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Fast scrolling seismograph trace drawn directly with a CustomPainter.
class Seismograph extends StatelessWidget {
  const Seismograph({
    super.key,
    required this.samples,
    required this.capacity,
    required this.frame,
  });

  final List<double> samples;
  final int capacity;
  final int frame;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return CustomPaint(
      painter: _SeismoPainter(
        samples,
        capacity,
        frame,
        scheme.primary,
        scheme.outlineVariant,
        scheme.onSurfaceVariant,
      ),
      size: Size.infinite,
    );
  }
}

class _SeismoPainter extends CustomPainter {
  _SeismoPainter(
    this.samples,
    this.capacity,
    this.frame,
    this.color,
    this.grid,
    this.label,
  );
  final List<double> samples;
  final int capacity;
  final int frame;
  final Color color;
  final Color grid;
  final Color label;

  @override
  void paint(Canvas canvas, Size size) {
    final mid = size.height / 2;
    final gp = Paint()
      ..color = grid.withValues(alpha: 0.5)
      ..strokeWidth = 1;
    for (var i = 1; i < 4; i++) {
      final y = size.height * i / 4;
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gp);
    }
    if (samples.isEmpty) return;
    // Auto-scale to the largest absolute value (min 0.2 m/s² full scale).
    final maxAbs =
        math.max(0.2, samples.map((e) => e.abs()).reduce(math.max)) * 1.1;
    final dx = size.width / (capacity - 1);
    final path = Path();
    final start = capacity - samples.length;
    for (var i = 0; i < samples.length; i++) {
      final x = (start + i) * dx;
      final y = mid - samples[i] / maxAbs * (size.height / 2 - 4);
      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }
    canvas.drawPath(
      path,
      Paint()
        ..color = color
        ..strokeWidth = 1.6
        ..style = PaintingStyle.stroke,
    );
    final tp = TextPainter(
      text: TextSpan(
        text: '±${maxAbs.toStringAsFixed(2)} m/s²',
        style: TextStyle(fontSize: 10, color: label),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(canvas, const Offset(6, 4));
  }

  @override
  bool shouldRepaint(_SeismoPainter old) =>
      old.frame != frame || old.color != color;
}
