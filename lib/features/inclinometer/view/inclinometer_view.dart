import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/widgets/readout.dart';
import '../../../core/widgets/state_views.dart';
import '../../../core/widgets/tool_scaffold.dart';
import '../controller/inclinometer_controller.dart';
import '../widgets/tilt_dial.dart';

class InclinometerView extends GetView<InclinometerController> {
  const InclinometerView({super.key});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return ToolScaffold(
      title: 'Inclinometer',
      onSave: controller.save,
      info:
          'X = left/right tilt (roll), Y = forward/back tilt (pitch), measured '
          'with the phone lying on the surface. "Edge" is the rotation of the '
          'phone when stood upright on one edge.\n\nPlace the phone on a known '
          'flat surface and tap Zero to calibrate. Hold freezes the readings.',
      body: Obx(() {
        if (!controller.available.value) {
          return SensorUnavailableView(
            sensorName: 'Accelerometer',
            onRetry: controller.retry,
          );
        }
        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Row(
              children: [
                Expanded(
                  child: Obx(
                    () => TiltDial(
                      angle: controller.xAngle.value,
                      label: 'X axis',
                      color: scheme.primary,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Obx(
                    () => TiltDial(
                      angle: controller.yAngle.value,
                      label: 'Y axis',
                      color: scheme.tertiary,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Obx(
              () => Row(
                children: [
                  StatTile(
                    label: 'TOTAL TILT',
                    value: '${controller.total.value.toStringAsFixed(1)}°',
                  ),
                  StatTile(
                    label: 'EDGE',
                    value: '${controller.edgeAngle.value.toStringAsFixed(1)}°',
                  ),
                  StatTile(
                    label: 'STATUS',
                    value: controller.hold.value ? 'HOLD' : 'LIVE',
                    highlight: controller.hold.value,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            SectionCard(
              title: 'Smoothing (low-pass filter)',
              child: Obx(
                () => Slider(
                  value: controller.smoothing.value,
                  onChanged: controller.setSmoothing,
                  label: controller.smoothing.value < 0.3
                      ? 'Fast'
                      : controller.smoothing.value > 0.7
                      ? 'Very smooth'
                      : 'Balanced',
                  divisions: 10,
                ),
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: Obx(
                    () => FilledButton.tonalIcon(
                      onPressed: controller.toggleHold,
                      icon: Icon(
                        controller.hold.value
                            ? Icons.play_arrow_rounded
                            : Icons.pause_rounded,
                      ),
                      label: Text(controller.hold.value ? 'Resume' : 'Hold'),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: FilledButton.icon(
                    onPressed: controller.zero,
                    icon: const Icon(Icons.adjust_rounded),
                    label: const Text('Zero'),
                  ),
                ),
              ],
            ),
            TextButton(
              onPressed: controller.resetZero,
              child: const Text('Reset calibration'),
            ),
          ],
        );
      }),
    );
  }
}
