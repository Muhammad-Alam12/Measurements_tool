import 'dart:math' as math;

import 'package:camera/camera.dart';
import 'package:flutter/widgets.dart';
import 'package:get/get.dart';
import 'package:permission_handler/permission_handler.dart';

import '../../../core/mixins/keep_awake_mixin.dart';
import '../../../core/services/camera_helper.dart';
import '../../../core/services/feedback_service.dart';
import '../../../core/services/history_service.dart';
import '../../../core/services/permission_service.dart';
import '../../../core/services/tilt_sensor.dart';
import '../../../core/utils/math_utils.dart';

class PlumbBobController extends GetxController
    with KeepAwakeMixin, WidgetsBindingObserver {
  static const tolerance = 0.5;

  final _perm = Get.find<PermissionService>();
  final _history = Get.find<HistoryService>();
  final _feedback = Get.find<FeedbackService>();
  late final TiltSensor _sensor;

  final available = true.obs;

  /// Angle of gravity in the screen plane relative to the phone's long axis,
  /// degrees (0 = phone perfectly vertical / plumb).
  final deviation = 0.0.obs;

  /// Tilt of the screen away from vertical (forward/back lean).
  final lean = 0.0.obs;
  final isPlumb = false.obs;

  final cameraMode = false.obs;
  final cameraPermission = PermState.checking.obs;
  final cameraReady = false.obs;
  CameraController? camera;

  @override
  void onInit() {
    super.onInit();
    WidgetsBinding.instance.addObserver(this);
    _sensor = TiltSensor(
      onData: _onData,
      onUnavailable: () => available.value = false,
      alpha: 0.1,
    )..start();
  }

  void _onData(double x, double y, double z) {
    // Screen-plane rotation; 0 when the long edge is vertical.
    deviation.value = MathUtils.radToDeg(math.atan2(-x, y));
    lean.value = MathUtils.radToDeg(math.atan2(z, math.sqrt(x * x + y * y)));
    final plumb = deviation.value.abs() <= tolerance;
    if (plumb && !isPlumb.value) _feedback.heavy();
    isPlumb.value = plumb;
  }

  Future<void> toggleCamera() async {
    if (cameraMode.value) {
      cameraMode.value = false;
      await _stopCamera();
      return;
    }
    cameraMode.value = true;
    cameraPermission.value = await _perm.request(Permission.camera);
    if (cameraPermission.value == PermState.granted) await _startCamera();
  }

  Future<void> _startCamera() async {
    try {
      camera = await CameraHelper.openBack(preset: ResolutionPreset.medium);
      cameraReady.value = camera != null;
    } catch (_) {
      cameraReady.value = false;
      cameraMode.value = false;
      Get.snackbar(
        'Camera unavailable',
        'Showing graphic mode instead',
        snackPosition: SnackPosition.BOTTOM,
      );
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
    if (!cameraMode.value) return;
    if (state == AppLifecycleState.paused) {
      _stopCamera();
    } else if (state == AppLifecycleState.resumed &&
        camera == null &&
        cameraPermission.value == PermState.granted) {
      _startCamera();
    }
  }

  void retry() {
    available.value = true;
    _sensor.start();
  }

  void save() => _history.add(
    toolId: 'plumb_bob',
    toolName: 'Plumb Bob',
    value: '${deviation.value.abs().toStringAsFixed(1)}° from vertical',
    details: isPlumb.value
        ? 'Plumb (±$tolerance°)'
        : 'Lean ${lean.value.toStringAsFixed(1)}°',
  );

  @override
  void onClose() {
    WidgetsBinding.instance.removeObserver(this);
    _sensor.stop();
    camera?.dispose();
    super.onClose();
  }
}
