import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../app/theme/app_theme.dart';
import '../../../core/services/permission_service.dart';
import '../../../core/widgets/camera_preview_box.dart';
import '../../../core/widgets/state_views.dart';
import '../../../core/widgets/tool_scaffold.dart';
import '../controller/plumb_bob_controller.dart';
import '../widgets/plumb_painter.dart';

class PlumbBobView extends GetView<PlumbBobController> {
  const PlumbBobView({super.key});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return ToolScaffold(
      title: 'Plumb Bob',
      onSave: controller.save,
      info:
          'Graphic mode: press the phone\'s long edge against a post, door '
          'frame or wall. The bob hangs along true gravity; when it lines up '
          'with the dashed axis (±0.5°) the edge is plumb.\n\nCamera mode: the '
          'solid line is true vertical in the scene. Compare it with the edge '
          'of a wall, pole or building in view, keeping the phone upright.',
      actions: [
        Obx(
          () => IconButton(
            tooltip: controller.cameraMode.value
                ? 'Graphic mode'
                : 'Camera mode',
            onPressed: controller.toggleCamera,
            icon: Icon(
              controller.cameraMode.value
                  ? Icons.draw_rounded
                  : Icons.photo_camera_rounded,
            ),
          ),
        ),
      ],
      body: Obx(() {
        if (!controller.available.value) {
          return SensorUnavailableView(
            sensorName: 'Accelerometer',
            onRetry: controller.retry,
          );
        }
        if (controller.cameraMode.value &&
            controller.cameraPermission.value != PermState.granted &&
            controller.cameraPermission.value != PermState.checking) {
          return PermissionView(
            state: controller.cameraPermission.value,
            icon: Icons.photo_camera_rounded,
            title: 'Camera access needed',
            reason:
                'Camera mode overlays a true-vertical line on the live view. '
                'You can keep using graphic mode without it.',
            onRequest: () async {
              controller.cameraMode.value = false;
              await controller.toggleCamera();
            },
          );
        }
        final cam = controller.camera;
        final useCam =
            controller.cameraMode.value &&
            controller.cameraReady.value &&
            cam != null;
        return Stack(
          fit: StackFit.expand,
          children: [
            if (useCam) CoverCameraPreview(controller: cam),
            Obx(
              () => CustomPaint(
                painter: PlumbPainter(
                  deviation: controller.deviation.value,
                  color: controller.isPlumb.value
                      ? AppTheme.ok
                      : (useCam ? Colors.yellowAccent : scheme.primary),
                  guide: useCam ? Colors.white70 : scheme.outline,
                  overCamera: useCam,
                ),
              ),
            ),
            Positioned(
              left: 16,
              right: 16,
              bottom: 24,
              child: Obx(() {
                final plumb = controller.isPlumb.value;
                return Card(
                  color: plumb ? AppTheme.ok : null,
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        _Value(
                          label: 'FROM VERTICAL',
                          value:
                              '${controller.deviation.value.abs().toStringAsFixed(1)}°',
                          light: plumb,
                        ),
                        _Value(
                          label: 'STATUS',
                          value: plumb
                              ? 'PLUMB'
                              : (controller.deviation.value > 0
                                    ? 'Lean ◀'
                                    : 'Lean ▶'),
                          light: plumb,
                        ),
                        _Value(
                          label: 'FWD/BACK',
                          value: '${controller.lean.value.toStringAsFixed(1)}°',
                          light: plumb,
                        ),
                      ],
                    ),
                  ),
                );
              }),
            ),
          ],
        );
      }),
    );
  }
}

class _Value extends StatelessWidget {
  const _Value({required this.label, required this.value, required this.light});
  final String label;
  final String value;
  final bool light;

  @override
  Widget build(BuildContext context) {
    final c = light ? Colors.white : null;
    // Shrinks instead of overflowing on narrow phones or large font sizes.
    return Expanded(
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Column(
          children: [
            Text(
              label,
              style: Theme.of(context).textTheme.labelSmall?.copyWith(color: c),
            ),
            Text(
              value,
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w800,
                color: c,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
