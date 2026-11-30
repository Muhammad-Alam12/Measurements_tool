import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controller/ruler_calibration_controller.dart';

class RulerCalibrationView extends GetView<RulerCalibrationController> {
  const RulerCalibrationView({super.key});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Calibrate ruler'),
        actions: [
          TextButton(
            onPressed: controller.resetToHardware,
            child: const Text('Reset'),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 8),
            child: Text(
              'Hold any bank / ID card upright against the screen, its corner in '
              'the top-left corner of the outline and its left edge on the screen '
              'edge. Adjust until the outline\'s right edge (53.98 mm short side) '
              'matches the card exactly. The long side may run off-screen.',
              style: TextStyle(color: scheme.onSurfaceVariant),
            ),
          ),
          Expanded(
            child: ClipRect(
              child: OverflowBox(
                alignment: Alignment.topLeft,
                maxHeight: double.infinity,
                child: Obx(() {
                  final px = controller.pxPerMm.value;
                  return Container(
                    margin: const EdgeInsets.only(left: 0, top: 8),
                    width: CardSpec.heightMm * px,
                    height: CardSpec.widthMm * px,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          scheme.primary.withValues(alpha: 0.25),
                          scheme.tertiary.withValues(alpha: 0.25),
                        ],
                      ),
                      border: Border.all(color: scheme.primary, width: 2),
                      borderRadius: BorderRadius.circular(3.18 * px),
                    ),
                    child: Center(
                      child: RotatedBox(
                        quarterTurns: 1,
                        child: Text(
                          '85.60 × 53.98 mm',
                          style: TextStyle(
                            color: scheme.primary,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                  );
                }),
              ),
            ),
          ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
              child: Column(
                children: [
                  Obx(
                    () => Row(
                      children: [
                        IconButton.filledTonal(
                          onPressed: () => controller.nudge(-0.005),
                          icon: const Icon(Icons.remove_rounded),
                        ),
                        Expanded(
                          child: Slider(
                            min: controller.minValue,
                            max: controller.maxValue,
                            value: controller.pxPerMm.value,
                            onChanged: controller.set,
                          ),
                        ),
                        IconButton.filledTonal(
                          onPressed: () => controller.nudge(0.005),
                          icon: const Icon(Icons.add_rounded),
                        ),
                      ],
                    ),
                  ),
                  Obx(
                    () => Text(
                      '${controller.pxPerMm.value.toStringAsFixed(3)} px/mm · '
                      '${(controller.pxPerMm.value * 25.4).toStringAsFixed(1)} px/in',
                    ),
                  ),
                  const SizedBox(height: 8),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed: controller.save,
                      icon: const Icon(Icons.check_rounded),
                      label: const Text('Save calibration'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
