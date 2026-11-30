import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/widgets/tool_scaffold.dart';
import '../controller/protractor_controller.dart';
import '../widgets/protractor_painter.dart';

class ProtractorView extends GetView<ProtractorController> {
  const ProtractorView({super.key});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return ToolScaffold(
      title: 'Protractor',
      onSave: controller.save,
      info:
          'Lay a small object on the screen with its corner on the centre '
          'point. Drag either arm to line up with each edge. Use 360° mode for '
          'reflex angles, the lock to freeze the reading and snap for whole degrees.',
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
            child: Row(
              children: [
                Obx(
                  () => SegmentedButton<ProtractorMode>(
                    segments: const [
                      ButtonSegment(
                        value: ProtractorMode.half,
                        label: Text('180°'),
                      ),
                      ButtonSegment(
                        value: ProtractorMode.full,
                        label: Text('360°'),
                      ),
                    ],
                    selected: {controller.mode.value},
                    onSelectionChanged: (s) => controller.setMode(s.first),
                  ),
                ),
                const Spacer(),
                Obx(
                  () => IconButton.filledTonal(
                    tooltip: 'Snap to 1°',
                    isSelected: controller.snap.value,
                    onPressed: controller.snap.toggle,
                    icon: const Icon(Icons.grid_on_rounded),
                  ),
                ),
                Obx(
                  () => IconButton.filledTonal(
                    tooltip: controller.locked.value ? 'Unlock' : 'Lock',
                    isSelected: controller.locked.value,
                    onPressed: controller.toggleLock,
                    icon: Icon(
                      controller.locked.value
                          ? Icons.lock_rounded
                          : Icons.lock_open_rounded,
                    ),
                  ),
                ),
                IconButton(
                  tooltip: 'Reset',
                  onPressed: controller.reset,
                  icon: const Icon(Icons.restart_alt_rounded),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: Obx(
              () => Column(
                children: [
                  Text(
                    '${controller.displayAngle.toStringAsFixed(1)}°',
                    style: Theme.of(context).textTheme.displayMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                      color: controller.locked.value ? scheme.tertiary : null,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                  Text(
                    'Reflex ${controller.reflex.toStringAsFixed(1)}°'
                    '${controller.locked.value ? '  ·  LOCKED' : ''}',
                    style: TextStyle(color: scheme.onSurfaceVariant),
                  ),
                ],
              ),
            ),
          ),
          Expanded(
            child: LayoutBuilder(
              builder: (context, c) {
                final size = c.biggest;
                return GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onPanStart: (d) =>
                      controller.onPanStart(d.localPosition, size),
                  onPanUpdate: (d) =>
                      controller.onPanUpdate(d.localPosition, size),
                  onPanEnd: (_) => controller.onPanEnd(),
                  child: Obx(
                    () => CustomPaint(
                      size: size,
                      painter: ProtractorPainter(
                        center: controller.center(size),
                        radius: controller.radius(size),
                        full: controller.mode.value == ProtractorMode.full,
                        armA: controller.armA.value,
                        armB: controller.armB.value,
                        scaleColor: scheme.onSurface,
                        accent: scheme.primary,
                        secondary: scheme.tertiary,
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
