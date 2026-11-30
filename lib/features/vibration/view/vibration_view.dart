import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/widgets/readout.dart';
import '../../../core/widgets/state_views.dart';
import '../../../core/widgets/tool_scaffold.dart';
import '../controller/vibration_controller.dart';
import '../widgets/seismograph.dart';

class VibrationView extends GetView<VibrationController> {
  const VibrationView({super.key});

  @override
  Widget build(BuildContext context) {
    return ToolScaffold(
      title: 'Vibration Meter',
      onSave: controller.save,
      info:
          'Place the phone on the surface you want to monitor (washing '
          'machine, table, floor). The seismograph shows linear acceleration '
          'with gravity removed. Peak, RMS and an approximate Mercalli '
          'intensity are calculated from the trace.',
      body: Obx(() {
        if (!controller.available.value) {
          return SensorUnavailableView(
            sensorName: 'Accelerometer',
            onRetry: controller.start,
          );
        }
        return Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              SizedBox(
                width: double.infinity,
                child: Obx(
                  () => SegmentedButton<VibAxis>(
                    segments: const [
                      ButtonSegment(value: VibAxis.total, label: Text('Total')),
                      ButtonSegment(value: VibAxis.x, label: Text('X')),
                      ButtonSegment(value: VibAxis.y, label: Text('Y')),
                      ButtonSegment(value: VibAxis.z, label: Text('Z')),
                    ],
                    selected: {controller.axis.value},
                    onSelectionChanged: (s) => controller.setAxis(s.first),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Obx(
                () => BigReadout(
                  value: controller.current.value.abs().toStringAsFixed(3),
                  unit: 'm/s²',
                  fontSize: 48,
                  caption: controller.running.value
                      ? controller.intensity
                      : 'PAUSED',
                ),
              ),
              const SizedBox(height: 12),
              Expanded(
                child: Card(
                  elevation: 0,
                  color: Theme.of(
                    context,
                  ).colorScheme.surfaceContainerHighest.withValues(alpha: 0.5),
                  child: Padding(
                    padding: const EdgeInsets.all(8),
                    child: Obx(
                      () => Seismograph(
                        samples: controller.samples.toList(),
                        capacity: VibrationController.window,
                        frame: controller.frame.value,
                      ),
                    ),
                  ),
                ),
              ),
              Obx(
                () => Row(
                  children: [
                    StatTile(
                      label: 'PEAK',
                      value: controller.peak.value.toStringAsFixed(3),
                    ),
                    StatTile(
                      label: 'RMS',
                      value: controller.rms.value.toStringAsFixed(3),
                    ),
                    StatTile(
                      label: 'PEAK (g)',
                      value: (controller.peak.value / 9.80665).toStringAsFixed(
                        4,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              SafeArea(
                top: false,
                child: Row(
                  children: [
                    Expanded(
                      child: Obx(
                        () => FilledButton.tonalIcon(
                          onPressed: controller.toggle,
                          icon: Icon(
                            controller.running.value
                                ? Icons.pause_rounded
                                : Icons.play_arrow_rounded,
                          ),
                          label: Text(
                            controller.running.value ? 'Pause' : 'Resume',
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: controller.reset,
                        icon: const Icon(Icons.restart_alt_rounded),
                        label: const Text('Reset'),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      }),
    );
  }
}
