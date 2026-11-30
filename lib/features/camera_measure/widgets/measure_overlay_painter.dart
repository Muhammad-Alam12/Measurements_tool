import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../controller/measure_geometry.dart';

/// Draws the reference line and the measured shape with length labels.
class MeasureOverlayPainter extends CustomPainter {
  MeasureOverlayPainter({
    required this.refPoints,
    required this.points,
    required this.shape,
    required this.labelFor,
    required this.refLabel,
    this.mmPerPx,
  });

  final List<Offset> refPoints;
  final List<Offset> points;
  final MeasureShape shape;
  final double? mmPerPx;

  /// Formats a length in millimetres for a segment label.
  final String Function(double mm) labelFor;
  final String refLabel;

  static const shapeColor = Color(0xFFFFA000);
  static const refColor = Color(0xFF5C6BC0);

  @override
  void paint(Canvas canvas, Size size) {
    _drawReference(canvas);
    _drawShape(canvas);
  }

  void _drawReference(Canvas canvas) {
    if (refPoints.isEmpty) return;
    final line = Paint()
      ..color = refColor
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round;
    if (refPoints.length == 2) {
      _dashed(canvas, refPoints[0], refPoints[1], line);
      _label(canvas, refPoints[0], refPoints[1], refLabel, refColor);
    }
    for (final p in refPoints) {
      _knob(canvas, p, refColor);
    }
  }

  void _drawShape(Canvas canvas) {
    if (points.isEmpty) return;
    final stroke = Paint()
      ..color = shapeColor
      ..strokeWidth = 3.5
      ..style = PaintingStyle.stroke
      ..strokeJoin = StrokeJoin.round
      ..strokeCap = StrokeCap.round;
    final k = mmPerPx;

    if (shape == MeasureShape.circle) {
      if (points.length == 2) {
        final r = (points[1] - points[0]).distance;
        canvas.drawCircle(
          points[0],
          r,
          Paint()..color = shapeColor.withValues(alpha: 0.18),
        );
        canvas.drawCircle(points[0], r, stroke);
        canvas.drawLine(points[0], points[1], stroke);
        if (k != null) {
          _label(canvas, points[0], points[1], labelFor(r * k), shapeColor);
        }
      }
    } else {
      final path = Path()..moveTo(points.first.dx, points.first.dy);
      for (final p in points.skip(1)) {
        path.lineTo(p.dx, p.dy);
      }
      final closed = shape.closed && points.length > 2;
      if (closed) {
        path.close();
        canvas.drawPath(
          path,
          Paint()..color = shapeColor.withValues(alpha: 0.18),
        );
      }
      canvas.drawPath(path, stroke);
      if (k != null) {
        for (var i = 0; i + 1 < points.length; i++) {
          final d = (points[i + 1] - points[i]).distance * k;
          _label(canvas, points[i], points[i + 1], labelFor(d), shapeColor);
        }
        if (closed) {
          final d = (points.first - points.last).distance * k;
          _label(canvas, points.last, points.first, labelFor(d), shapeColor);
        }
      }
    }
    for (final p in points) {
      _knob(canvas, p, shapeColor);
    }
  }

  void _knob(Canvas canvas, Offset p, Color c) {
    canvas.drawCircle(p, 11, Paint()..color = Colors.white);
    canvas.drawCircle(p, 8, Paint()..color = c);
  }

  void _dashed(Canvas canvas, Offset a, Offset b, Paint paint) {
    final total = (b - a).distance;
    if (total == 0) return;
    final dir = (b - a) / total;
    const dash = 10.0, gap = 6.0;
    var t = 0.0;
    while (t < total) {
      final e = math.min(t + dash, total);
      canvas.drawLine(a + dir * t, a + dir * e, paint);
      t = e + gap;
    }
  }

  /// A pill label centred on the segment, rotated along it and kept upright.
  void _label(Canvas canvas, Offset a, Offset b, String text, Color c) {
    if ((b - a).distance < 24) return;
    final tp = TextPainter(
      text: TextSpan(
        text: text,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 14,
          fontWeight: FontWeight.w700,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    var angle = math.atan2(b.dy - a.dy, b.dx - a.dx);
    if (angle > math.pi / 2) angle -= math.pi;
    if (angle < -math.pi / 2) angle += math.pi;
    final mid = (a + b) / 2;
    canvas
      ..save()
      ..translate(mid.dx, mid.dy)
      ..rotate(angle);
    final r = RRect.fromRectAndRadius(
      Rect.fromCenter(
        center: Offset.zero,
        width: tp.width + 16,
        height: tp.height + 8,
      ),
      const Radius.circular(14),
    );
    canvas.drawRRect(r, Paint()..color = c);
    tp.paint(canvas, Offset(-tp.width / 2, -tp.height / 2));
    canvas.restore();
  }

  @override
  bool shouldRepaint(MeasureOverlayPainter old) => true;
}
