import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../app/theme/app_theme.dart';
import '../../../core/widgets/live_line_chart.dart';
import '../../../core/widgets/readout.dart';
import '../../../core/widgets/state_views.dart';
import '../../../core/widgets/tool_scaffold.dart';
import '../controller/magnetometer_controller.dart';

class MagnetometerView extends GetView<MagnetometerController> {
  const MagnetometerView({super.key});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return ToolScaffold(
      title: 'Metal Detector',
      onSave: controller.save,
      info:
          'Measures the magnetic field in microtesla (µT). Earth\'s field is '
          'about 25–65 µT. Ferrous metal (iron, steel, nails, studs) and magnets '
          'raise the reading when the top of the phone is moved close to them.\n\n'
          'Tap "Set baseline" away from metal, then sweep slowly. The alarm beeps '
          'faster as the field rises above the threshold. Non-ferrous metals '
          '(gold, aluminium, copper) are NOT detected.',
      actions: [
        Obx(
          () => IconButton(
            tooltip: controller.alarmOn.value
                ? 'Disable alarm'
                : 'Enable alarm',
            onPressed: controller.toggleAlarm,
            icon: Icon(
              controller.alarmOn.value
                  ? Icons.notifications_active_rounded
                  : Icons.notifications_off_rounded,
            ),
          ),
        ),
      ],
      body: Obx(() {
        if (!controller.available.value) {
          return SensorUnavailableView(
            sensorName: 'Magnetometer',
            onRetry: controller.start,
          );
        }
        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Obx(() {
              controller.tick.value;
              final alarm = controller.alarm.value;
              final m = controller.magnitude.value;
              final level = (m / 300).clamp(0.0, 1.0);
              return Column(
                children: [
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 150),
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: (alarm ? AppTheme.danger : scheme.primary)
                          .withValues(alpha: 0.12 + level * 0.3),
                    ),
                    child: Icon(
                      Icons.track_changes_rounded,
                      size: 72,
                      color: alarm ? AppTheme.danger : scheme.primary,
                    ),
                  ),
                  const SizedBox(height: 8),
                  BigReadout(
                    value: m.toStringAsFixed(1),
                    unit: 'µT',
                    color: alarm ? AppTheme.danger : null,
                    caption: alarm
                        ? 'METAL / MAGNET DETECTED'
                        : controller.baseline.value != null
                        ? 'Δ ${controller.delta >= 0 ? '+' : ''}${controller.delta.toStringAsFixed(1)} µT from baseline'
                        : 'Magnetic field strength',
                  ),
                  const SizedBox(height: 8),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: LinearProgressIndicator(
                      value: level,
                      minHeight: 12,
                      color: alarm ? AppTheme.danger : scheme.primary,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      StatTile(
                        label: 'X',
                        value: controller.x.value.toStringAsFixed(1),
                      ),
                      StatTile(
                        label: 'Y',
                        value: controller.y.value.toStringAsFixed(1),
                      ),
                      StatTile(
                        label: 'Z',
                        value: controller.z.value.toStringAsFixed(1),
                      ),
                    ],
                  ),
                  SectionCard(
                    title: 'Live (µT)',
                    child: LiveLineChart(
                      samples: controller.stats.samples,
                      minY: 0,
                      color: alarm ? AppTheme.danger : scheme.primary,
                      threshold: controller.threshold.value,
                    ),
                  ),
                ],
              );
            }),
            const SizedBox(height: 8),
            SectionCard(
              title: 'Alarm threshold',
              child: Obx(
                () => Row(
                  children: [
                    Expanded(
                      child: Slider(
                        min: 30,
                        max: 300,
                        divisions: 54,
                        value: controller.threshold.value.clamp(30, 300),
                        label:
                            '${controller.threshold.value.toStringAsFixed(0)} µT',
                        onChanged: controller.setThreshold,
                      ),
                    ),
                    Text('${controller.threshold.value.toStringAsFixed(0)} µT'),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: FilledButton.icon(
                    onPressed: controller.calibrateBaseline,
                    icon: const Icon(Icons.adjust_rounded),
                    label: const Text('Set baseline'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: OutlinedButton(
                    onPressed: () {
                      controller.clearBaseline();
                      controller.resetStats();
                    },
                    child: const Text('Reset'),
                  ),
                ),
              ],
            ),
          ],
        );
      }),
    );
  }
}
