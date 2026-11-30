import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/widgets/readout.dart';
import '../../../core/widgets/state_views.dart';
import '../../../core/widgets/tool_scaffold.dart';
import '../controller/slope_controller.dart';
import '../widgets/slope_graphic.dart';

class SlopeView extends GetView<SlopeController> {
  const SlopeView({super.key});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return ToolScaffold(
      title: 'Slope Angle',
      onSave: controller.save,
      info:
          'Lay the phone flat on the surface (ramp, roof, driveway, table). '
          'The steepest slope is shown in degrees, percent grade (rise/run × 100) '
          'and ratio 1:x (run per unit of rise). The arrow points downhill.\n\n'
          'Phone cases with a camera bump add error: zero the tool on a known '
          'flat surface first.',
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
            const SizedBox(height: 8),
            Obx(
              () => BigReadout(
                value: controller.degrees.value.toStringAsFixed(1),
                unit: '°',
                caption: controller.hold.value ? 'HOLD' : 'slope angle',
                color: controller.hold.value ? scheme.tertiary : null,
              ),
            ),
            const SizedBox(height: 8),
            Obx(
              () => SlopeGraphic(
                degrees: controller.degrees.value,
                color: scheme.primary,
              ),
            ),
            const SizedBox(height: 12),
            Obx(
              () => Row(
                children: [
                  StatTile(
                    label: 'GRADE',
                    value: '${controller.percent.toStringAsFixed(1)}%',
                    highlight: true,
                  ),
                  StatTile(label: 'RATIO', value: controller.ratioText),
                ],
              ),
            ),
            Obx(
              () => Row(
                children: [
                  StatTile(
                    label: 'ALONG LENGTH',
                    value:
                        '${controller.alongLength.value.toStringAsFixed(1)}°',
                  ),
                  StatTile(
                    label: 'ALONG WIDTH',
                    value: '${controller.alongWidth.value.toStringAsFixed(1)}°',
                  ),
                  Expanded(
                    child: Card(
                      elevation: 0,
                      child: Padding(
                        padding: const EdgeInsets.all(10),
                        child: Column(
                          children: [
                            Text(
                              'DOWNHILL',
                              style: Theme.of(context).textTheme.labelMedium,
                            ),
                            Transform.rotate(
                              angle: controller.degrees.value < 0.3
                                  ? 0
                                  : controller.downhill.value,
                              child: Icon(
                                controller.degrees.value < 0.3
                                    ? Icons.check_circle_rounded
                                    : Icons.arrow_upward_rounded,
                                size: 30,
                                color: scheme.primary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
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
            const SizedBox(height: 8),
            const SectionCard(
              title: 'Quick reference',
              child: Text(
                'Wheelchair ramp (ADA): max 1:12 (4.8°, 8.3%)\n'
                'Drainage / patio fall: ~1:60 to 1:80 (1–2%)\n'
                'Gutter fall: ~1:200 to 1:500\n'
                'Driveway: up to ~12–15% grade',
              ),
            ),
          ],
        );
      }),
    );
  }
}
