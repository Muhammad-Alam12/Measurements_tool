import 'dart:io';

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/services/permission_service.dart';
import '../../../core/widgets/camera_preview_box.dart';
import '../../../core/widgets/state_views.dart';
import '../../../core/widgets/tool_scaffold.dart';
import '../controller/angle_camera_controller.dart';
import '../widgets/angle_overlay_painter.dart';

class AngleCameraView extends GetView<AngleCameraController> {
  const AngleCameraView({super.key});

  @override
  Widget build(BuildContext context) {
    final accent = Theme.of(context).colorScheme.primaryContainer;
    return ToolScaffold(
      title: 'Camera Angle',
      onSave: controller.save,
      info:
          'Point the camera at the object. Drag the centre knob onto the '
          'corner (vertex), then drag the two outer knobs along each edge. '
          'Tap the shutter to freeze the frame for fine adjustment.\n\n'
          'Hold the phone parallel to the surface you measure to avoid '
          'perspective distortion.',
      body: Obx(() {
        if (controller.permission.value != PermState.granted) {
          return PermissionView(
            state: controller.permission.value,
            icon: Icons.photo_camera_rounded,
            title: 'Camera access needed',
            reason:
                'The angle tool overlays measuring arms on the live camera view.',
            onRequest: controller.requestAndStart,
          );
        }
        if (controller.cameraError.value != null) {
          return SensorUnavailableView(
            sensorName: 'Camera',
            message: controller.cameraError.value,
            onRetry: controller.requestAndStart,
          );
        }
        return LayoutBuilder(
          builder: (context, c) {
            controller.setSize(c.biggest);
            return Stack(
              fit: StackFit.expand,
              children: [
                Obx(() {
                  final path = controller.capturedPath.value;
                  if (path != null) {
                    return Image.file(File(path), fit: BoxFit.cover);
                  }
                  final cam = controller.camera;
                  if (!controller.cameraReady.value || cam == null) {
                    return const ColoredBox(
                      color: Colors.black,
                      child: Center(child: CircularProgressIndicator()),
                    );
                  }
                  return CoverCameraPreview(controller: cam);
                }),
                GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onPanStart: (d) => controller.onPanStart(d.localPosition),
                  onPanUpdate: (d) => controller.onPanUpdate(d.localPosition),
                  onPanEnd: (_) => controller.onPanEnd(),
                  child: Obx(
                    () => CustomPaint(
                      painter: AngleOverlayPainter(
                        vertex: Offset(
                          controller.vertex.value.dx * c.maxWidth,
                          controller.vertex.value.dy * c.maxHeight,
                        ),
                        armA: Offset(
                          controller.armA.value.dx * c.maxWidth,
                          controller.armA.value.dy * c.maxHeight,
                        ),
                        armB: Offset(
                          controller.armB.value.dx * c.maxWidth,
                          controller.armB.value.dy * c.maxHeight,
                        ),
                        color: accent,
                      ),
                    ),
                  ),
                ),
                Positioned(
                  top: 16,
                  left: 0,
                  right: 0,
                  child: Center(
                    child: Obx(() {
                      // Touch reactive values so the readout updates.
                      controller.vertex.value;
                      controller.armA.value;
                      controller.armB.value;
                      return _Readout(
                        angle: controller.angle,
                        reflex: controller.reflex,
                        frozen: controller.frozen.value,
                      );
                    }),
                  ),
                ),
                Positioned(
                  bottom: 32,
                  left: 0,
                  right: 0,
                  child: Center(
                    child: Obx(
                      () => FloatingActionButton.large(
                        heroTag: 'freeze',
                        onPressed: controller.toggleFreeze,
                        child: Icon(
                          controller.frozen.value
                              ? Icons.play_arrow_rounded
                              : Icons.camera_rounded,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            );
          },
        );
      }),
    );
  }
}

class _Readout extends StatelessWidget {
  const _Readout({
    required this.angle,
    required this.reflex,
    required this.frozen,
  });

  final double angle;
  final double reflex;
  final bool frozen;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.55),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            '${angle.toStringAsFixed(1)}°',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 44,
              fontWeight: FontWeight.w800,
              fontFeatures: [FontFeature.tabularFigures()],
            ),
          ),
          Text(
            'Reflex ${reflex.toStringAsFixed(1)}°${frozen ? '  ·  FROZEN' : ''}',
            style: const TextStyle(color: Colors.white70),
          ),
        ],
      ),
    );
  }
}
