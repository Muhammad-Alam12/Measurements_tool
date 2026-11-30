import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/widgets/tool_scaffold.dart';
import '../controller/ruler_controller.dart';
import '../widgets/ruler_painter.dart';

class RulerView extends GetView<RulerController> {
  const RulerView({super.key});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return ToolScaffold(
      title: 'Smart Ruler',
      onSave: controller.save,
      info:
          'Place the object along the screen (left edge = cm, right edge = '
          'inches). Drag the two markers to its ends; the length between them '
          'is shown in the middle.\n\nFor best accuracy calibrate once with any '
          'bank or ID card (85.60 mm), using the card icon.',
      actions: [
        IconButton(
          tooltip: 'Calibrate',
          icon: const Icon(Icons.credit_card_rounded),
          onPressed: controller.calibrate,
        ),
      ],
      body: LayoutBuilder(
        builder: (context, c) {
          controller.setBounds(c.maxHeight);
          return GestureDetector(
            behavior: HitTestBehavior.opaque,
            onPanStart: (d) => controller.onPanStart(d.localPosition.dy),
            onPanUpdate: (d) => controller.onPanUpdate(d.localPosition.dy),
            onPanEnd: (_) => controller.onPanEnd(),
            onDoubleTap: controller.resetMarkers,
            child: Stack(
              children: [
                Positioned.fill(
                  child: Obx(
                    () => CustomPaint(
                      painter: RulerPainter(
                        pxPerMm: controller.pxPerMm,
                        markerA: controller.markerA.value,
                        markerB: controller.markerB.value,
                        tickColor: scheme.onSurface,
                        accent: scheme.primary,
                        textStyle: TextStyle(color: scheme.onSurface),
                      ),
                    ),
                  ),
                ),
                Align(
                  alignment: const Alignment(0, 0.85),
                  child: Obx(() {
                    final metric = controller.primary.value == RulerUnit.metric;
                    final main = metric
                        ? controller.lengthCm.toStringAsFixed(2)
                        : controller.lengthIn.toStringAsFixed(3);
                    final secondary = metric
                        ? '${controller.lengthMm.toStringAsFixed(1)} mm · ${controller.lengthIn.toStringAsFixed(2)} in'
                        : '${controller.lengthCm.toStringAsFixed(2)} cm · ${controller.lengthMm.toStringAsFixed(1)} mm';
                    return GestureDetector(
                      onTap: controller.toggleUnit,
                      child: Card(
                        elevation: 4,
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 22,
                            vertical: 14,
                          ),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text.rich(
                                TextSpan(
                                  children: [
                                    TextSpan(
                                      text: main,
                                      style: Theme.of(context)
                                          .textTheme
                                          .headlineLarge
                                          ?.copyWith(
                                            fontWeight: FontWeight.w800,
                                            fontFeatures: const [
                                              FontFeature.tabularFigures(),
                                            ],
                                          ),
                                    ),
                                    TextSpan(
                                      text: metric ? ' cm' : ' in',
                                      style: Theme.of(
                                        context,
                                      ).textTheme.titleMedium,
                                    ),
                                  ],
                                ),
                              ),
                              Text(
                                secondary,
                                style: TextStyle(
                                  color: scheme.onSurfaceVariant,
                                ),
                              ),
                              if (!controller.display.isCalibrated.value)
                                Padding(
                                  padding: const EdgeInsets.only(top: 6),
                                  child: Text(
                                    'Not calibrated · tap card icon',
                                    style: TextStyle(
                                      fontSize: 11,
                                      color: scheme.error,
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ),
                    );
                  }),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
