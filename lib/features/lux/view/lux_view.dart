import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/widgets/live_line_chart.dart';
import '../../../core/widgets/readout.dart';
import '../../../core/widgets/state_views.dart';
import '../../../core/widgets/tool_scaffold.dart';
import '../controller/lux_controller.dart';
import '../widgets/lux_reference_table.dart';

class LuxView extends GetView<LuxController> {
  const LuxView({super.key});

  @override
  Widget build(BuildContext context) {
    return ToolScaffold(
      title: 'Lux Meter',
      onSave: controller.save,
      info:
          'Reads the ambient light sensor, usually next to the front camera '
          'at the top of the screen. Point the screen toward the light you want '
          'to measure and keep your hand and shadow clear of the sensor.\n\n'
          'Phone light sensors are not lab-calibrated; expect ±10–20% '
          'compared with a dedicated lux meter.',
      body: Obx(() {
        if (controller.sensorMissing.value) {
          return SensorUnavailableView(
            sensorName: 'Light sensor',
            message:
                'No ambient light readings were received. This device may '
                'not have a light sensor, or it is not reporting right now. '
                'Try changing the light level, then tap Try again.',
            onRetry: controller.start,
          );
        }
        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Obx(() {
              controller.tick.value;
              final s = controller.stats;
              return Column(
                children: [
                  BigReadout(
                    value: controller.lux.value.toStringAsFixed(
                      controller.lux.value < 10 ? 1 : 0,
                    ),
                    unit: 'lx',
                    caption: controller.paused.value
                        ? 'PAUSED'
                        : controller.waiting.value
                        ? 'Waiting for the sensor…'
                        : controller.describe(controller.lux.value),
                  ),
                  const SizedBox(height: 12),
                  MinAvgMaxRow(
                    min: s.hasData ? s.min.toStringAsFixed(0) : '--',
                    avg: s.hasData ? s.avg.toStringAsFixed(0) : '--',
                    max: s.hasData ? s.max.toStringAsFixed(0) : '--',
                  ),
                  const SizedBox(height: 8),
                  SectionCard(
                    title: 'Live',
                    child: LiveLineChart(
                      samples: s.samples,
                      minY: 0,
                      color: const Color(0xFFFFB300),
                    ),
                  ),
                ],
              );
            }),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: Obx(
                    () => FilledButton.tonalIcon(
                      onPressed: controller.togglePause,
                      icon: Icon(
                        controller.paused.value
                            ? Icons.play_arrow_rounded
                            : Icons.pause_rounded,
                      ),
                      label: Text(controller.paused.value ? 'Resume' : 'Pause'),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: controller.resetStats,
                    icon: const Icon(Icons.restart_alt_rounded),
                    label: const Text('Reset stats'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            SectionCard(
              title: 'Recommended light levels',
              child: Obx(() {
                controller.tick.value;
                return LuxReferenceTable(current: controller.lux.value);
              }),
            ),
          ],
        );
      }),
    );
  }
}
