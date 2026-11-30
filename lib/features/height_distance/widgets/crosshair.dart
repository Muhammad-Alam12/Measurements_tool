import 'package:flutter/material.dart';

class Crosshair extends StatelessWidget {
  const Crosshair({super.key, required this.color});
  final Color color;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: CustomPaint(size: Size.infinite, painter: _CrossPainter(color)),
    );
  }
}

class _CrossPainter extends CustomPainter {
  _CrossPainter(this.color);
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final p = Paint()
      ..color = color
      ..strokeWidth = 2;
    final shadow = Paint()
      ..color = Colors.black54
      ..strokeWidth = 4;
    for (final paint in [shadow, p]) {
      canvas.drawLine(c - const Offset(40, 0), c - const Offset(10, 0), paint);
      canvas.drawLine(c + const Offset(10, 0), c + const Offset(40, 0), paint);
      canvas.drawLine(c - const Offset(0, 40), c - const Offset(0, 10), paint);
      canvas.drawLine(c + const Offset(0, 10), c + const Offset(0, 40), paint);
    }
    canvas.drawCircle(c, 3, p);
    canvas.drawCircle(
      c,
      24,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5,
    );
  }

  @override
  bool shouldRepaint(_CrossPainter old) => old.color != color;
}
