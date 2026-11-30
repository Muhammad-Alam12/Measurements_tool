import 'dart:math' as math;

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

/// Scrolling line chart for live sensor data (fl_chart).
class LiveLineChart extends StatelessWidget {
  const LiveLineChart({
    super.key,
    required this.samples,
    this.minY,
    this.maxY,
    this.height = 160,
    this.color,
    this.unit = '',
    this.threshold,
  });

  final List<double> samples;
  final double? minY;
  final double? maxY;
  final double height;
  final Color? color;
  final String unit;
  final double? threshold;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final c = color ?? scheme.primary;
    final spots = <FlSpot>[
      for (var i = 0; i < samples.length; i++) FlSpot(i.toDouble(), samples[i]),
    ];
    double lo = minY ?? (samples.isEmpty ? 0 : samples.reduce(math.min));
    double hi = maxY ?? (samples.isEmpty ? 1 : samples.reduce(math.max));
    if (minY == null || maxY == null) {
      final pad = math.max((hi - lo) * 0.15, 1);
      if (minY == null) lo = lo - pad;
      if (maxY == null) hi = hi + pad;
    }
    if (hi <= lo) hi = lo + 1;

    return SizedBox(
      height: height,
      child: spots.length < 2
          ? Center(
              child: Text(
                'Collecting data…',
                style: TextStyle(color: scheme.onSurfaceVariant),
              ),
            )
          : LineChart(
              LineChartData(
                minY: lo,
                maxY: hi,
                minX: 0,
                maxX: math.max(spots.length - 1, 1).toDouble(),
                clipData: const FlClipData.all(),
                lineTouchData: const LineTouchData(enabled: false),
                borderData: FlBorderData(show: false),
                gridData: FlGridData(
                  drawVerticalLine: false,
                  getDrawingHorizontalLine: (_) => FlLine(
                    color: scheme.outlineVariant.withValues(alpha: 0.4),
                    strokeWidth: 1,
                  ),
                ),
                titlesData: FlTitlesData(
                  topTitles: const AxisTitles(),
                  rightTitles: const AxisTitles(),
                  bottomTitles: const AxisTitles(),
                  leftTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 44,
                      getTitlesWidget: (v, meta) => SideTitleWidget(
                        meta: meta,
                        child: Text(
                          v.toStringAsFixed(v.abs() < 10 ? 1 : 0),
                          style: TextStyle(
                            fontSize: 10,
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                extraLinesData: threshold == null
                    ? const ExtraLinesData()
                    : ExtraLinesData(
                        horizontalLines: [
                          HorizontalLine(
                            y: threshold!,
                            color: scheme.error,
                            strokeWidth: 1.5,
                            dashArray: [6, 4],
                          ),
                        ],
                      ),
                lineBarsData: [
                  LineChartBarData(
                    spots: spots,
                    isCurved: true,
                    curveSmoothness: 0.2,
                    preventCurveOverShooting: true,
                    color: c,
                    barWidth: 2.5,
                    dotData: const FlDotData(show: false),
                    belowBarData: BarAreaData(
                      show: true,
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          c.withValues(alpha: 0.35),
                          c.withValues(alpha: 0.0),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              duration: Duration.zero,
            ),
    );
  }
}
