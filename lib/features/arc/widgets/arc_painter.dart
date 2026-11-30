import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Draws the arc (bold), its full circle (faint), chord, radii and height.
class ArcPainter extends CustomPainter {
  ArcPainter({
    required this.theta,
    required this.arcColor,
    required this.lineColor,
    required this.accentColor,
  });

  /// Central angle in radians, or null for a placeholder 120° arc.
  final double? theta;
  final Color arcColor;
  final Color lineColor;
  final Color accentColor;

  @override
  void paint(Canvas canvas, Size size) {
    final t = (theta ?? 2 * math.pi / 3).clamp(0.02, 2 * math.pi);
    final half = t / 2;

    // Arc is symmetric about the vertical axis, apex on top.
    // Points relative to centre (unit radius): angle measured from "up".
    Offset p(double a) => Offset(math.sin(a), -math.cos(a));

    // Bounding box of the drawn figure (arc + centre) in unit coords.
    double minX = 0, maxX = 0, minY = 0, maxY = 0;
    void inc(Offset o) {
      minX = math.min(minX, o.dx);
      maxX = math.max(maxX, o.dx);
      minY = math.min(minY, o.dy);
      maxY = math.max(maxY, o.dy);
    }

    for (var i = 0; i <= 64; i++) {
      inc(p(-half + t * i / 64));
    }
    const pad = 22.0;
    final scale = math.min(
      (size.width - 2 * pad) / math.max(maxX - minX, 0.2),
      (size.height - 2 * pad) / math.max(maxY - minY, 0.2),
    );
    final r = scale;
    final centre = Offset(
      size.width / 2 - (minX + maxX) / 2 * scale,
      size.height / 2 - (minY + maxY) / 2 * scale,
    );
    Offset w(Offset u) => centre + u * r;

    final faint = Paint()
      ..color = lineColor.withValues(alpha: 0.18)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    final line = Paint()
      ..color = lineColor.withValues(alpha: 0.7)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    final arc = Paint()
      ..color = arcColor
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 5;
    final accent = Paint()
      ..color = accentColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;

    // Full circle (clipped by canvas if large).
    canvas.save();
    canvas.clipRect(Offset.zero & size);
    canvas.drawCircle(centre, r, faint);
    canvas.restore();

    final a = w(p(-half)), b = w(p(half));
    // Radii
    canvas.drawLine(centre, a, line);
    canvas.drawLine(centre, b, line);
    // Chord
    if (t < 2 * math.pi - 0.01) canvas.drawLine(a, b, accent);
    // Height (sagitta) from chord midpoint to apex
    final mid = Offset((a.dx + b.dx) / 2, (a.dy + b.dy) / 2);
    final apex = w(p(0));
    _dashed(canvas, mid, apex, accent);
    // Angle marker at centre
    final ar = math.min(28.0, r * 0.35);
    canvas.drawArc(
      Rect.fromCircle(center: centre, radius: ar),
      -math.pi / 2 - half,
      t,
      false,
      line,
    );
    // The arc itself
    canvas.drawArc(
      Rect.fromCircle(center: centre, radius: r),
      -math.pi / 2 - half,
      t,
      false,
      arc,
    );
    canvas.drawCircle(centre, 3, Paint()..color = lineColor);

    _label(canvas, 'θ', centre + Offset(0, -ar - 12), lineColor);
    _label(canvas, 'r', (centre + a) / 2 + const Offset(-10, 0), lineColor);
    if (t < 2 * math.pi - 0.01 && (b - a).distance > 24) {
      _label(canvas, 'c', mid + const Offset(0, 12), accentColor);
    }
    // Only label the rise when it is long enough not to collide with c and L.
    if ((apex - mid).distance > 28) {
      _label(canvas, 'h', (mid + apex) / 2 + const Offset(10, 0), accentColor);
    }
    _label(canvas, 'L', apex + const Offset(0, -14), arcColor);
  }

  void _dashed(Canvas c, Offset from, Offset to, Paint paint) {
    final d = to - from;
    final len = d.distance;
    if (len < 1) return;
    final dir = d / len;
    for (double s = 0; s < len; s += 8) {
      c.drawLine(from + dir * s, from + dir * math.min(s + 4, len), paint);
    }
  }

  void _label(Canvas c, String text, Offset at, Color color) {
    final tp = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          color: color,
          fontSize: 14,
          fontWeight: FontWeight.w700,
          fontStyle: FontStyle.italic,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(c, at - Offset(tp.width / 2, tp.height / 2));
  }

  @override
  bool shouldRepaint(ArcPainter old) =>
      old.theta != theta || old.arcColor != arcColor;
}
