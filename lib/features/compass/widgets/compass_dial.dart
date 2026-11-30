import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Rotating compass card. The card rotates by -heading so north stays north.
class CompassDial extends StatelessWidget {
  const CompassDial({super.key, required this.heading});

  final double heading;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return AspectRatio(
      aspectRatio: 1,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Transform.rotate(
            angle: -heading * math.pi / 180,
            child: CustomPaint(
              size: Size.infinite,
              painter: _CardPainter(
                fg: scheme.onSurface,
                bg: scheme.surfaceContainerHighest,
                north: const Color(0xFFE53935),
              ),
            ),
          ),
          // Fixed lubber line at the top.
          Align(
            alignment: Alignment.topCenter,
            child: Icon(
              Icons.arrow_drop_down_rounded,
              size: 48,
              color: scheme.primary,
            ),
          ),
          Container(
            width: 14,
            height: 14,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: scheme.primary,
            ),
          ),
        ],
      ),
    );
  }
}

class _CardPainter extends CustomPainter {
  _CardPainter({required this.fg, required this.bg, required this.north});
  final Color fg;
  final Color bg;
  final Color north;

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final r = size.shortestSide / 2 - 24;
    canvas.drawCircle(c, r, Paint()..color = bg);
    canvas.drawCircle(
      c,
      r,
      Paint()
        ..color = fg.withValues(alpha: 0.2)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2,
    );

    for (var d = 0; d < 360; d += 2) {
      final a = (d - 90) * math.pi / 180;
      final major = d % 30 == 0;
      final mid = d % 10 == 0;
      final len = major ? 18.0 : (mid ? 11.0 : 5.0);
      final dir = Offset(math.cos(a), math.sin(a));
      canvas.drawLine(
        c + dir * r,
        c + dir * (r - len),
        Paint()
          ..color = d == 0 ? north : fg.withValues(alpha: major ? 0.9 : 0.5)
          ..strokeWidth = major ? 2.4 : 1,
      );
      if (major && d % 90 != 0) {
        _text(
          canvas,
          '$d',
          c + dir * (r - 32),
          12,
          fg.withValues(alpha: 0.8),
          -a - math.pi / 2,
        );
      }
    }
    const cardinals = {0: 'N', 90: 'E', 180: 'S', 270: 'W'};
    cardinals.forEach((d, l) {
      final a = (d - 90) * math.pi / 180;
      final dir = Offset(math.cos(a), math.sin(a));
      _text(
        canvas,
        l,
        c + dir * (r - 42),
        26,
        d == 0 ? north : fg,
        -a - math.pi / 2,
        bold: true,
      );
    });

    // Needle.
    final needle = Path()
      ..moveTo(c.dx, c.dy - r * 0.55)
      ..lineTo(c.dx - 10, c.dy)
      ..lineTo(c.dx + 10, c.dy)
      ..close();
    canvas.drawPath(needle, Paint()..color = north);
    final tail = Path()
      ..moveTo(c.dx, c.dy + r * 0.55)
      ..lineTo(c.dx - 10, c.dy)
      ..lineTo(c.dx + 10, c.dy)
      ..close();
    canvas.drawPath(tail, Paint()..color = fg.withValues(alpha: 0.35));
  }

  void _text(
    Canvas canvas,
    String s,
    Offset at,
    double size,
    Color color,
    double rotation, {
    bool bold = false,
  }) {
    final tp = TextPainter(
      text: TextSpan(
        text: s,
        style: TextStyle(
          fontSize: size,
          color: color,
          fontWeight: bold ? FontWeight.w800 : FontWeight.w500,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    canvas.save();
    canvas.translate(at.dx, at.dy);
    canvas.rotate(-rotation);
    tp.paint(canvas, Offset(-tp.width / 2, -tp.height / 2));
    canvas.restore();
  }

  @override
  bool shouldRepaint(_CardPainter old) => old.fg != fg || old.bg != bg;
}
