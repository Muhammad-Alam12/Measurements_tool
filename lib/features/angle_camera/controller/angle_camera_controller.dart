import 'dart:math' as math;

import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:permission_handler/permission_handler.dart';

import '../../../core/mixins/keep_awake_mixin.dart';
import '../../../core/services/camera_helper.dart';
import '../../../core/services/feedback_service.dart';
import '../../../core/services/history_service.dart';
import '../../../core/services/permission_service.dart';
import '../../../core/utils/math_utils.dart';

enum AngleHandle { vertex, armA, armB }

class AngleCameraController extends GetxController
    with KeepAwakeMixin, WidgetsBindingObserver {
  final _perm = Get.find<PermissionService>();
  final _history = Get.find<HistoryService>();
  final _feedback = Get.find<FeedbackService>();

  final permission = PermState.checking.obs;
  final cameraReady = false.obs;
  final cameraError = RxnString();
  final frozen = false.obs;
  final capturedPath = RxnString();
  CameraController? camera;

  /// Handle positions normalised to the overlay size (0..1).
  final vertex = const Offset(0.5, 0.62).obs;
  final armA = const Offset(0.85, 0.62).obs;
  final armB = const Offset(0.72, 0.30).obs;
  AngleHandle? _active;
  Size _size = const Size(1, 1);

  double get angle {
    final a = _toPx(armA.value) - _toPx(vertex.value);
    final b = _toPx(armB.value) - _toPx(vertex.value);
    final d =
        MathUtils.radToDeg(
          math.atan2(b.dy, b.dx) - math.atan2(a.dy, a.dx),
        ).abs() %
        360;
    return d > 180 ? 360 - d : d;
  }

  double get reflex => 360 - angle;

  @override
  void onInit() {
    super.onInit();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void onReady() {
    super.onReady();
    requestAndStart();
  }

  Future<void> requestAndStart() async {
    permission.value = await _perm.request(Permission.camera);
    if (permission.value == PermState.granted) await _startCamera();
  }

  Future<void> _startCamera() async {
    try {
      cameraError.value = null;
      camera = await CameraHelper.openBack();
      if (camera == null) {
        cameraError.value = 'No camera found on this device.';
        return;
      }
      cameraReady.value = true;
    } on CameraException catch (e) {
      cameraError.value = e.description ?? e.code;
    }
  }

  Future<void> _stopCamera() async {
    cameraReady.value = false;
    final c = camera;
    camera = null;
    await c?.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (permission.value != PermState.granted) return;
    if (state == AppLifecycleState.inactive ||
        state == AppLifecycleState.paused) {
      _stopCamera();
    } else if (state == AppLifecycleState.resumed &&
        camera == null &&
        !frozen.value) {
      _startCamera();
    }
  }

  void setSize(Size s) => _size = s;
  Offset _toPx(Offset n) => Offset(n.dx * _size.width, n.dy * _size.height);

  void onPanStart(Offset p) {
    final candidates = {
      AngleHandle.vertex: _toPx(vertex.value),
      AngleHandle.armA: _toPx(armA.value),
      AngleHandle.armB: _toPx(armB.value),
    };
    AngleHandle? best;
    var bestD = double.infinity;
    candidates.forEach((k, v) {
      final d = (v - p).distance;
      if (d < bestD) {
        bestD = d;
        best = k;
      }
    });
    _active = bestD < 80 ? best : null;
    if (_active != null) _feedback.selection();
  }

  void onPanUpdate(Offset p) {
    final n = Offset(
      (p.dx / _size.width).clamp(0.0, 1.0),
      (p.dy / _size.height).clamp(0.0, 1.0),
    );
    switch (_active) {
      case AngleHandle.vertex:
        final delta = n - vertex.value;
        vertex.value = n;
        // Move the arms with the vertex so the angle is preserved.
        armA.value = _clampN(armA.value + delta);
        armB.value = _clampN(armB.value + delta);
      case AngleHandle.armA:
        armA.value = n;
      case AngleHandle.armB:
        armB.value = n;
      case null:
        break;
    }
  }

  Offset _clampN(Offset o) =>
      Offset(o.dx.clamp(0.0, 1.0), o.dy.clamp(0.0, 1.0));

  void onPanEnd() => _active = null;

  Future<void> toggleFreeze() async {
    _feedback.medium();
    if (frozen.value) {
      frozen.value = false;
      capturedPath.value = null;
      if (camera == null) {
        await _startCamera();
      } else {
        await camera!.resumePreview();
      }
      return;
    }
    final c = camera;
    if (c == null || !c.value.isInitialized) return;
    try {
      final file = await c.takePicture();
      capturedPath.value = file.path;
    } catch (_) {
      await c.pausePreview();
    }
    frozen.value = true;
  }

  void save() => _history.add(
    toolId: 'angle_camera',
    toolName: 'Camera Angle',
    value: '${angle.toStringAsFixed(1)}°',
    details: 'Reflex ${reflex.toStringAsFixed(1)}°',
  );

  @override
  void onClose() {
    WidgetsBinding.instance.removeObserver(this);
    camera?.dispose();
    super.onClose();
  }
}
