import 'package:flutter/material.dart';

import '../../../app/theme/app_theme.dart';

/// Circular 2D bubble level. [x]/[y] are tilt degrees; range is ±[maxDeg].
class CircularBubble extends StatelessWidget {
  const CircularBubble({
    super.key,
    required this.x,
    required this.y,
    required this.level,
    this.maxDeg = 10,
  });

  final double x; // roll
  final double y; // pitch
  final bool level;
  final double maxDeg;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return LayoutBuilder(
      builder: (context, c) {
        final size = c.biggest.shortestSide;
        final r = size / 2;
        const bubbleR = 26.0;
        // Bubble floats toward the raised side: +x right, +pitch up the screen.
        var dx = (x / maxDeg) * (r - bubbleR);
        var dy = (-y / maxDeg) * (r - bubbleR);
        final dist = Offset(dx, dy).distance;
        if (dist > r - bubbleR) {
          dx = dx / dist * (r - bubbleR);
          dy = dy / dist * (r - bubbleR);
        }
        final color = level ? AppTheme.ok : scheme.primary;
        return SizedBox(
          width: size,
          height: size,
          child: Stack(
            alignment: Alignment.center,
            children: [
              Container(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      color.withValues(alpha: 0.10),
                      color.withValues(alpha: 0.28),
                    ],
                  ),
                  border: Border.all(color: color, width: 2),
                ),
              ),
              for (final f in [0.66, 0.33])
                Container(
                  width: size * f,
                  height: size * f,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: scheme.outline.withValues(alpha: 0.6),
                    ),
                  ),
                ),
              Container(
                width: 1,
                height: size,
                color: scheme.outline.withValues(alpha: 0.5),
              ),
              Container(
                width: size,
                height: 1,
                color: scheme.outline.withValues(alpha: 0.5),
              ),
              Container(
                width: bubbleR * 2 + 8,
                height: bubbleR * 2 + 8,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: scheme.onSurface, width: 1.5),
                ),
              ),
              AnimatedContainer(
                duration: const Duration(milliseconds: 60),
                transform: Matrix4.translationValues(dx, dy, 0),
                width: bubbleR * 2,
                height: bubbleR * 2,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    center: const Alignment(-0.3, -0.4),
                    colors: [Colors.white, color.withValues(alpha: 0.9)],
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: color.withValues(alpha: 0.5),
                      blurRadius: 12,
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

/// Linear vial level. [deg] tilt; bubble moves toward the raised end.
class BarBubble extends StatelessWidget {
  const BarBubble({
    super.key,
    required this.deg,
    required this.level,
    this.vertical = false,
    this.maxDeg = 10,
    this.label,
  });

  final double deg;
  final bool level;
  final bool vertical;
  final double maxDeg;
  final String? label;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final color = level ? AppTheme.ok : scheme.primary;
    return LayoutBuilder(
      builder: (context, c) {
        final long = vertical ? c.maxHeight : c.maxWidth;
        const thick = 54.0;
        const bubbleLen = 70.0;
        final travel = (long - bubbleLen) / 2;
        final t = (deg / maxDeg).clamp(-1.0, 1.0) * travel;
        return SizedBox(
          width: vertical ? thick : long,
          height: vertical ? long : thick,
          child: Stack(
            alignment: Alignment.center,
            children: [
              Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(thick / 2),
                  gradient: LinearGradient(
                    begin: vertical
                        ? Alignment.centerLeft
                        : Alignment.topCenter,
                    end: vertical
                        ? Alignment.centerRight
                        : Alignment.bottomCenter,
                    colors: [
                      color.withValues(alpha: 0.35),
                      color.withValues(alpha: 0.15),
                      color.withValues(alpha: 0.35),
                    ],
                  ),
                  border: Border.all(color: color, width: 2),
                ),
              ),
              for (final s in [-1, 1])
                Transform.translate(
                  offset: vertical
                      ? Offset(0, s * (bubbleLen / 2 + 4))
                      : Offset(s * (bubbleLen / 2 + 4), 0),
                  child: Container(
                    width: vertical ? thick : 2,
                    height: vertical ? 2 : thick,
                    color: scheme.onSurface.withValues(alpha: 0.7),
                  ),
                ),
              Transform.translate(
                offset: vertical ? Offset(0, -t) : Offset(t, 0),
                child: Container(
                  width: vertical ? thick - 14 : bubbleLen,
                  height: vertical ? bubbleLen : thick - 14,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(thick),
                    gradient: RadialGradient(
                      center: const Alignment(-0.3, -0.5),
                      radius: 1.2,
                      colors: [Colors.white, color.withValues(alpha: 0.85)],
                    ),
                  ),
                ),
              ),
              if (label != null)
                Positioned(
                  right: vertical ? null : 12,
                  bottom: vertical ? 12 : null,
                  child: Text(
                    label!,
                    style: Theme.of(context).textTheme.labelSmall,
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}
