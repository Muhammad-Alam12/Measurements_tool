import 'dart:io';

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/services/permission_service.dart';
import '../../../core/widgets/camera_preview_box.dart';
import '../../../core/widgets/state_views.dart';
import '../../../core/widgets/tool_scaffold.dart';
import '../controller/camera_measure_controller.dart';
import '../widgets/measure_overlay_painter.dart';

class CameraMeasureView extends GetView<CameraMeasureController> {
  const CameraMeasureView({super.key});

  @override
  Widget build(BuildContext context) {
    return ToolScaffold(
      title: 'Camera Measure',
      onSave: controller.save,
      actions: [
        IconButton(
          tooltip: 'Reference object',
          icon: const Icon(Icons.credit_card_rounded),
          onPressed: () => _pickReference(context),
        ),
      ],
      info:
          'Measure from a photo, on any phone.\n\n'
          '1. Put a known object flat beside what you measure: a bank or ID '
          'card (85.6 mm) or an A4 sheet. Pick it with the card icon.\n'
          '2. Tap the shutter to freeze the photo.\n'
          '3. Tap both ends of the reference\'s long side.\n'
          '4. Choose Line, Path, Area, Rectangle or Circle and tap the points.\n\n'
          'Drag any point to fine-tune. For accurate results keep the phone '
          'parallel to the surface, and keep the reference on the same flat '
          'surface and distance as the object.',
      body: Obx(() {
        if (controller.permission.value != PermState.granted &&
            controller.useCamera) {
          return PermissionView(
            state: controller.permission.value,
            icon: Icons.photo_camera_rounded,
            title: 'Camera access needed',
            reason: 'Camera Measure draws on a photo of what you measure.',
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
        return Column(
          children: [
            Expanded(child: _canvas()),
            _Toolbar(controller: controller),
          ],
        );
      }),
    );
  }

  Widget _canvas() {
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
              if (!controller.useCamera) {
                return const ColoredBox(color: Colors.black87);
              }
              if (!controller.cameraReady.value || cam == null) {
                return const ColoredBox(
                  color: Colors.black,
                  child: Center(child: CircularProgressIndicator()),
                );
              }
              return CoverCameraPreview(controller: cam);
            }),
            _Gestures(controller: controller),
            Positioned(
              top: 12,
              left: 12,
              right: 12,
              child: Obx(() {
                controller.points.length;
                controller.refPoints.length;
                controller.unit.value;
                return _Readout(controller: controller);
              }),
            ),
            Positioned(
              right: 16,
              bottom: 16,
              child: Obx(
                () => FloatingActionButton(
                  heroTag: 'freeze',
                  tooltip: controller.frozen.value ? 'Live view' : 'Freeze',
                  onPressed: controller.toggleFreeze,
                  child: Icon(
                    controller.frozen.value
                        ? Icons.play_arrow_rounded
                        : Icons.camera_rounded,
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Future<void> _pickReference(BuildContext context) async {
    final picked = await showModalBottomSheet<ReferenceObject>(
      context: context,
      showDragHandle: true,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final r in ReferenceObject.values)
              ListTile(
                leading: Icon(
                  r == controller.reference.value
                      ? Icons.radio_button_checked
                      : Icons.radio_button_unchecked,
                ),
                title: Text(r.label),
                subtitle: r.millimetres == null
                    ? null
                    : Text('${r.millimetres} mm'),
                onTap: () => Navigator.pop(ctx, r),
              ),
          ],
        ),
      ),
    );
    if (picked == null) return;
    if (picked != ReferenceObject.custom) {
      controller.setReference(picked);
      return;
    }
    if (!context.mounted) return;
    final text = TextEditingController(
      text: controller.customRefMm.value?.toString() ?? '',
    );
    final mm = await showDialog<double>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Reference length'),
        content: TextField(
          controller: text,
          autofocus: true,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: const InputDecoration(
            labelText: 'Length',
            suffixText: 'cm',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              final v = double.tryParse(text.text.trim().replaceAll(',', '.'));
              Navigator.pop(ctx, v == null || v <= 0 ? null : v * 10);
            },
            child: const Text('Use'),
          ),
        ],
      ),
    );
    if (mm != null) {
      controller.setReference(ReferenceObject.custom, customMm: mm);
    }
  }
}

class _Gestures extends StatefulWidget {
  const _Gestures({required this.controller});
  final CameraMeasureController controller;

  @override
  State<_Gestures> createState() => _GesturesState();
}

class _GesturesState extends State<_Gestures> {
  bool _dragging = false;

  @override
  Widget build(BuildContext context) {
    final c = widget.controller;
    return GestureDetector(
      key: const Key('measure-canvas'),
      behavior: HitTestBehavior.opaque,
      onTapUp: (d) => c.onTap(d.localPosition),
      onPanStart: (d) => _dragging = c.onPanStart(d.localPosition),
      onPanUpdate: (d) {
        if (_dragging) c.onPanUpdate(d.localPosition);
      },
      onPanEnd: (_) {
        _dragging = false;
        c.onPanEnd();
      },
      child: Obx(() {
        c.points.toList();
        c.refPoints.toList();
        c.unit.value;
        c.shape.value;
        c.customRefMm.value;
        c.reference.value;
        final refMm = c.referenceMm;
        return CustomPaint(
          painter: MeasureOverlayPainter(
            refPoints: c.refPx,
            points: c.pointsPx,
            shape: c.shape.value,
            mmPerPx: c.mmPerPx,
            labelFor: c.len,
            refLabel: refMm == null ? 'Ref' : 'Ref ${c.len(refMm)}',
          ),
        );
      }),
    );
  }
}

class _Readout extends StatelessWidget {
  const _Readout({required this.controller});
  final CameraMeasureController controller;

  @override
  Widget build(BuildContext context) {
    final h = controller.headline;
    final d = controller.detail;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.6),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (h != null)
            Text(
              h,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 30,
                fontWeight: FontWeight.w800,
                fontFeatures: [FontFeature.tabularFigures()],
              ),
            ),
          if (d != null)
            Text(
              d,
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.white, fontSize: 14),
            ),
          Text(
            controller.status,
            textAlign: TextAlign.center,
            style: const TextStyle(color: Colors.white70, fontSize: 13),
          ),
        ],
      ),
    );
  }
}

class _Toolbar extends StatelessWidget {
  const _Toolbar({required this.controller});
  final CameraMeasureController controller;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Material(
      color: scheme.surfaceContainer,
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(8, 8, 8, 4),
          child: Obx(
            () => Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      ChoiceChip(
                        avatar: const Icon(Icons.credit_card, size: 18),
                        label: const Text('Reference'),
                        selected:
                            controller.target.value == TapTarget.reference,
                        onSelected: (_) =>
                            controller.setTarget(TapTarget.reference),
                      ),
                      const SizedBox(width: 6),
                      for (final s in MeasureShape.values) ...[
                        ChoiceChip(
                          label: Text(s.label),
                          selected:
                              controller.target.value == TapTarget.shape &&
                              controller.shape.value == s,
                          onSelected: (_) {
                            controller.setShape(s);
                            if (controller.calibrated) {
                              controller.setTarget(TapTarget.shape);
                            }
                          },
                        ),
                        const SizedBox(width: 6),
                      ],
                    ],
                  ),
                ),
                Row(
                  children: [
                    Expanded(
                      child: SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: [
                            for (final u in MeasureUnits.all)
                              Padding(
                                padding: const EdgeInsets.only(right: 4),
                                child: ChoiceChip(
                                  label: Text(u),
                                  visualDensity: VisualDensity.compact,
                                  selected: controller.unit.value == u,
                                  onSelected: (_) => controller.setUnit(u),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                    IconButton(
                      tooltip: 'Undo',
                      icon: const Icon(Icons.undo_rounded),
                      onPressed: controller.undo,
                    ),
                    IconButton(
                      tooltip: 'Clear',
                      icon: const Icon(Icons.delete_outline_rounded),
                      onPressed: controller.clearAll,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
