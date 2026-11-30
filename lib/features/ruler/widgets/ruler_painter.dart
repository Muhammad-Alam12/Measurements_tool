import 'package:flutter/material.dart';

/// Draws a metric scale on the left edge and an inch scale on the right edge,
/// plus the two measuring markers and the shaded span between them.
class RulerPainter extends CustomPainter {
  RulerPainter({
    required this.pxPerMm,
    required this.markerA,
    required this.markerB,
    required this.tickColor,
    required this.accent,
    required this.textStyle,
  });

  final double pxPerMm;
  final double markerA;
  final double markerB;
  final Color tickColor;
  final Color accent;
  final TextStyle textStyle;

  @override
  void paint(Canvas canvas, Size size) {
    final tick = Paint()
      ..color = tickColor
      ..strokeWidth = 1;

    // Shaded measured span.
    final top = markerA < markerB ? markerA : markerB;
    final bottom = markerA < markerB ? markerB : markerA;
    canvas.drawRect(
      Rect.fromLTRB(0, top, size.width, bottom),
      Paint()..color = accent.withValues(alpha: 0.12),
    );

    // Metric scale (left).
    final totalMm = (size.height / pxPerMm).floor();
    for (var mm = 0; mm <= totalMm; mm++) {
      final y = mm * pxPerMm;
      final len = mm % 10 == 0 ? 34.0 : (mm % 5 == 0 ? 22.0 : 12.0);
      tick.strokeWidth = mm % 10 == 0 ? 1.6 : 1;
      canvas.drawLine(Offset(0, y), Offset(len, y), tick);
      if (mm % 10 == 0 && mm > 0) {
        _label(canvas, '${mm ~/ 10}', Offset(38, y), alignLeft: true);
      }
    }
    _label(canvas, 'cm', const Offset(38, 10), alignLeft: true, small: true);

    // Imperial scale (right), 1/16 inch resolution.
    final pxPerInch = pxPerMm * 25.4;
    final sixteenth = pxPerInch / 16;
    final totalSixteenths = (size.height / sixteenth).floor();
    for (var i = 0; i <= totalSixteenths; i++) {
      final y = i * sixteenth;
      double len;
      if (i % 16 == 0) {
        len = 34;
      } else if (i % 8 == 0) {
        len = 26;
      } else if (i % 4 == 0) {
        len = 19;
      } else if (i % 2 == 0) {
        len = 13;
      } else {
        len = 8;
      }
      tick.strokeWidth = i % 16 == 0 ? 1.6 : 1;
      canvas.drawLine(Offset(size.width, y), Offset(size.width - len, y), tick);
      if (i % 16 == 0 && i > 0) {
        _label(
          canvas,
          '${i ~/ 16}',
          Offset(size.width - 38, y),
          alignLeft: false,
        );
      }
    }
    _label(
      canvas,
      'in',
      Offset(size.width - 38, 10),
      alignLeft: false,
      small: true,
    );

    // Markers.
    for (final y in [markerA, markerB]) {
      final p = Paint()
        ..color = accent
        ..strokeWidth = 2;
      canvas.drawLine(Offset(0, y), Offset(size.width, y), p);
      final handle = RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: Offset(size.width / 2, y),
          width: 56,
          height: 22,
        ),
        const Radius.circular(11),
      );
      canvas.drawRRect(handle, Paint()..color = accent);
      final grip = Paint()
        ..color = Colors.white
        ..strokeWidth = 2
        ..strokeCap = StrokeCap.round;
      for (final dx in [-8.0, 0.0, 8.0]) {
        canvas.drawLine(
          Offset(size.width / 2 + dx, y - 5),
          Offset(size.width / 2 + dx, y + 5),
          grip,
        );
      }
    }
  }

  void _label(
    Canvas canvas,
    String text,
    Offset at, {
    required bool alignLeft,
    bool small = false,
  }) {
    final tp = TextPainter(
      text: TextSpan(
        text: text,
        style: textStyle.copyWith(
          fontSize: small ? 11 : 13,
          fontWeight: small ? FontWeight.w400 : FontWeight.w700,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    final dx = alignLeft ? at.dx : at.dx - tp.width;
    tp.paint(canvas, Offset(dx, at.dy - tp.height / 2));
  }

  @override
  bool shouldRepaint(RulerPainter old) =>
      old.pxPerMm != pxPerMm ||
      old.markerA != markerA ||
      old.markerB != markerB ||
      old.tickColor != tickColor ||
      old.accent != accent;
}
