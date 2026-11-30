import 'package:flutter/material.dart';

/// Large primary reading with a unit and optional caption.
class BigReadout extends StatelessWidget {
  const BigReadout({
    super.key,
    required this.value,
    this.unit,
    this.caption,
    this.color,
    this.fontSize = 64,
  });

  final String value;
  final String? unit;
  final String? caption;
  final Color? color;
  final double fontSize;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final c = color ?? theme.colorScheme.onSurface;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          children: [
            Text(
              value,
              style: theme.textTheme.displayLarge?.copyWith(
                fontSize: fontSize,
                fontWeight: FontWeight.w700,
                color: c,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
            if (unit != null) ...[
              const SizedBox(width: 6),
              Text(
                unit!,
                style: theme.textTheme.titleLarge?.copyWith(
                  color: c.withValues(alpha: 0.7),
                ),
              ),
            ],
          ],
        ),
        if (caption != null)
          Text(
            caption!,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
      ],
    );
  }
}

/// Small labelled value tile used in rows of secondary readings.
class StatTile extends StatelessWidget {
  const StatTile({
    super.key,
    required this.label,
    required this.value,
    this.icon,
    this.highlight = false,
  });

  final String label;
  final String value;
  final IconData? icon;
  final bool highlight;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Expanded(
      child: Card(
        elevation: 0,
        color: highlight
            ? scheme.primaryContainer
            : scheme.surfaceContainerHighest.withValues(alpha: 0.6),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
          child: Column(
            children: [
              if (icon != null)
                Icon(icon, size: 18, color: scheme.onSurfaceVariant),
              Text(
                label,
                style: Theme.of(context).textTheme.labelMedium?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 4),
              FittedBox(
                child: Text(
                  value,
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Min / Avg / Max row.
class MinAvgMaxRow extends StatelessWidget {
  const MinAvgMaxRow({
    super.key,
    required this.min,
    required this.avg,
    required this.max,
  });

  final String min;
  final String avg;
  final String max;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        StatTile(label: 'MIN', value: min, icon: Icons.south_rounded),
        StatTile(label: 'AVG', value: avg, icon: Icons.horizontal_rule_rounded),
        StatTile(label: 'MAX', value: max, icon: Icons.north_rounded),
      ],
    );
  }
}

class SectionCard extends StatelessWidget {
  const SectionCard({super.key, required this.child, this.title, this.padding});

  final Widget child;
  final String? title;
  final EdgeInsetsGeometry? padding;

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      color: Theme.of(
        context,
      ).colorScheme.surfaceContainerHighest.withValues(alpha: 0.5),
      child: Padding(
        padding: padding ?? const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (title != null) ...[
              Text(title!, style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 8),
            ],
            child,
          ],
        ),
      ),
    );
  }
}
