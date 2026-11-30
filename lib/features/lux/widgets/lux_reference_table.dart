import 'package:flutter/material.dart';

/// Typical recommended illuminance levels (EN 12464-1 / IES guidance).
class LuxReferenceTable extends StatelessWidget {
  const LuxReferenceTable({super.key, this.current});

  final double? current;

  static const rows = <(String, int, int)>[
    ('Corridors, stairs', 100, 150),
    ('Living room', 150, 300),
    ('Kitchen (general)', 300, 500),
    ('Reading', 300, 500),
    ('Office / desk work', 500, 500),
    ('Classroom', 300, 500),
    ('Detailed work, drawing', 750, 1000),
    ('Precision work, inspection', 1000, 2000),
    ('Overcast day (outdoors)', 1000, 10000),
    ('Direct sunlight', 32000, 100000),
  ];

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Column(
      children: [
        for (final (name, lo, hi) in rows)
          Container(
            margin: const EdgeInsets.symmetric(vertical: 2),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(10),
              color: current != null && current! >= lo && current! <= hi
                  ? scheme.primaryContainer
                  : Colors.transparent,
            ),
            child: Row(
              children: [
                Expanded(child: Text(name)),
                Text(
                  lo == hi ? '$lo lx' : '$lo–$hi lx',
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
              ],
            ),
          ),
      ],
    );
  }
}
