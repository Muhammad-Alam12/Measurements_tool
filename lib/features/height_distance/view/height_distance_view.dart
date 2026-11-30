import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/services/permission_service.dart';
import '../../../core/widgets/camera_preview_box.dart';
import '../../../core/widgets/state_views.dart';
import '../../../core/widgets/tool_scaffold.dart';
import '../controller/height_distance_controller.dart';
import '../widgets/crosshair.dart';

class HeightDistanceView extends GetView<HeightDistanceController> {
  const HeightDistanceView({super.key});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return ToolScaffold(
      title: 'Height & Distance',
      onSave: controller.save,
      info:
          'Known eye height: enter the height of the phone above the ground '
          '(usually your eye level). Standing still, aim the crosshair at the '
          'BASE of the object and tap capture; then aim at the TOP and capture.\n'
          '  distance = h ÷ tan(base angle)\n'
          '  height = distance × (tan(top) − tan(base))\n\n'
          'Known distance: enter the horizontal distance to the object instead.\n'
          'Ground must be roughly level; accuracy drops for very far objects.',
      body: Obx(() {
        if (!controller.available.value) {
          return SensorUnavailableView(
            sensorName: 'Accelerometer',
            onRetry: controller.retry,
          );
        }
        final cam = controller.camera;
        final camOk = controller.cameraReady.value && cam != null;
        return Column(
          children: [
            Expanded(
              child: Stack(
                fit: StackFit.expand,
                children: [
                  if (camOk)
                    CoverCameraPreview(controller: cam)
                  else
                    Container(
                      color: Colors.black87,
                      alignment: Alignment.bottomCenter,
                      padding: const EdgeInsets.only(bottom: 70),
                      child:
                          controller.cameraPermission.value ==
                              PermState.checking
                          ? const SizedBox.shrink()
                          : TextButton.icon(
                              onPressed:
                                  controller.cameraPermission.value ==
                                      PermState.permanentlyDenied
                                  ? () => Get.find<PermissionService>()
                                        .openSettings()
                                  : controller.requestCamera,
                              icon: const Icon(
                                Icons.photo_camera_rounded,
                                color: Colors.white70,
                              ),
                              label: const Text(
                                'Enable camera for easier aiming',
                                style: TextStyle(color: Colors.white70),
                              ),
                            ),
                    ),
                  const Crosshair(color: Colors.yellowAccent),
                  Positioned(
                    top: 12,
                    left: 0,
                    right: 0,
                    child: Center(
                      child: Obx(
                        () => Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.black54,
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Text(
                            '${controller.elevation.value >= 0 ? '▲' : '▼'} ${controller.elevation.value.abs().toStringAsFixed(1)}°  ·  '
                            '${switch (controller.step.value) {
                              HdStep.base => 'Aim at the BASE',
                              HdStep.top => 'Aim at the TOP',
                              HdStep.done => 'Done',
                            }}',
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w700,
                              fontSize: 16,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    bottom: 12,
                    left: 0,
                    right: 0,
                    child: Center(
                      child: Obx(
                        () => controller.step.value == HdStep.done
                            ? FloatingActionButton.extended(
                                heroTag: 'hd',
                                onPressed: controller.reset,
                                icon: const Icon(Icons.restart_alt_rounded),
                                label: const Text('Measure again'),
                              )
                            : FloatingActionButton.extended(
                                heroTag: 'hd',
                                onPressed: controller.capture,
                                icon: const Icon(Icons.my_location_rounded),
                                label: Text(
                                  controller.step.value == HdStep.base
                                      ? 'Capture base'
                                      : 'Capture top',
                                ),
                              ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Container(
              color: scheme.surface,
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
              child: SafeArea(
                top: false,
                child: Column(
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Obx(
                            () => SegmentedButton<HdMode>(
                              segments: const [
                                ButtonSegment(
                                  value: HdMode.eyeHeight,
                                  label: Text('Eye height'),
                                ),
                                ButtonSegment(
                                  value: HdMode.knownDistance,
                                  label: Text('Distance'),
                                ),
                              ],
                              selected: {controller.mode.value},
                              onSelectionChanged: (s) =>
                                  controller.setMode(s.first),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        SizedBox(
                          width: 110,
                          child: Obx(
                            () => TextField(
                              controller: controller.inputController,
                              keyboardType:
                                  const TextInputType.numberWithOptions(
                                    decimal: true,
                                  ),
                              onChanged: controller.onInputChanged,
                              decoration: InputDecoration(
                                isDense: true,
                                suffixText: controller.unit,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Obx(() {
                      controller.baseAngle.value;
                      controller.topAngle.value;
                      controller.eyeHeightM.value;
                      controller.knownDistanceM.value;
                      return Row(
                        children: [
                          _Result(
                            label: 'DISTANCE',
                            value: controller.fmt(controller.distanceM),
                          ),
                          _Result(
                            label: 'HEIGHT',
                            value: controller.fmt(controller.heightM),
                            highlight: true,
                          ),
                        ],
                      );
                    }),
                  ],
                ),
              ),
            ),
          ],
        );
      }),
    );
  }
}

class _Result extends StatelessWidget {
  const _Result({
    required this.label,
    required this.value,
    this.highlight = false,
  });
  final String label;
  final String value;
  final bool highlight;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Expanded(
      child: Card(
        elevation: 0,
        color: highlight
            ? scheme.primaryContainer
            : scheme.surfaceContainerHighest,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            children: [
              Text(label, style: Theme.of(context).textTheme.labelMedium),
              Text(
                value,
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
