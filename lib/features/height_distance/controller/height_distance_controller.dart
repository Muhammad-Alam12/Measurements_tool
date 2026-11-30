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
import '../../../core/services/settings_service.dart';
import '../../../core/services/storage_service.dart';
import '../../../core/services/tilt_sensor.dart';
import '../../../core/utils/math_utils.dart';

enum HdMode { eyeHeight, knownDistance }

enum HdStep { base, top, done }

class HeightDistanceController extends GetxController
    with KeepAwakeMixin, WidgetsBindingObserver {
  static const ftPerM = 3.28084;

  final _perm = Get.find<PermissionService>();
  final _storage = Get.find<StorageService>();
  final _history = Get.find<HistoryService>();
  final _feedback = Get.find<FeedbackService>();
  final settings = Get.find<SettingsService>();
  late final TiltSensor _sensor;

  final available = true.obs;
  final cameraPermission = PermState.checking.obs;
  final cameraReady = false.obs;
  CameraController? camera;

  final mode = HdMode.eyeHeight.obs;
  final step = HdStep.base.obs;

  /// Live camera-axis elevation above horizon, degrees.
  final elevation = 0.0.obs;
  final baseAngle = RxnDouble();
  final topAngle = RxnDouble();

  /// Stored in metres internally.
  final eyeHeightM = 1.5.obs;
  final knownDistanceM = 10.0.obs;

  final inputController = TextEditingController();

  bool get metric => settings.metric.value;
  String get unit => metric ? 'm' : 'ft';
  double toDisplay(double m) => metric ? m : m * ftPerM;
  double fromDisplay(double v) => metric ? v : v / ftPerM;

  /// Horizontal distance to the object, metres.
  double? get distanceM {
    if (mode.value == HdMode.knownDistance) return knownDistanceM.value;
    final b = baseAngle.value;
    if (b == null || b >= -0.5) return null; // must point below horizon
    return eyeHeightM.value / math.tan(MathUtils.degToRad(-b));
  }

  /// Object height, metres.
  double? get heightM {
    final d = distanceM;
    final t = topAngle.value;
    final b = baseAngle.value;
    if (d == null || t == null || b == null) return null;
    return d *
        (math.tan(MathUtils.degToRad(t)) - math.tan(MathUtils.degToRad(b)));
  }

  @override
  void onInit() {
    super.onInit();
    WidgetsBinding.instance.addObserver(this);
    eyeHeightM.value = _storage.readDouble(StorageKeys.eyeHeight) ?? 1.5;
    _syncInput();
    _sensor = TiltSensor(
      onData: (x, y, z) => elevation.value = MathUtils.cameraElevation(x, y, z),
      onUnavailable: () => available.value = false,
      alpha: 0.08,
    )..start();
  }

  @override
  void onReady() {
    super.onReady();
    _initCamera();
  }

  Future<void> _initCamera() async {
    cameraPermission.value = await _perm.request(Permission.camera);
    if (cameraPermission.value != PermState.granted) return;
    try {
      camera = await CameraHelper.openBack(preset: ResolutionPreset.medium);
      cameraReady.value = camera != null;
    } catch (_) {
      cameraReady.value = false;
    }
  }

  void requestCamera() => _initCamera();

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (cameraPermission.value != PermState.granted) return;
    if (state == AppLifecycleState.paused) {
      cameraReady.value = false;
      camera?.dispose();
      camera = null;
    } else if (state == AppLifecycleState.resumed && camera == null) {
      _initCamera();
    }
  }

  void _syncInput() {
    final v = mode.value == HdMode.eyeHeight
        ? eyeHeightM.value
        : knownDistanceM.value;
    inputController.text = toDisplay(v).toStringAsFixed(2);
  }

  void setMode(HdMode m) {
    mode.value = m;
    _syncInput();
    reset();
  }

  void onInputChanged(String s) {
    final v = double.tryParse(s.replaceAll(',', '.'));
    if (v == null || v <= 0) return;
    final m = fromDisplay(v);
    if (mode.value == HdMode.eyeHeight) {
      eyeHeightM.value = m;
      _storage.write(StorageKeys.eyeHeight, m);
    } else {
      knownDistanceM.value = m;
    }
  }

  void capture() {
    _feedback.medium();
    if (step.value == HdStep.base) {
      if (mode.value == HdMode.eyeHeight && elevation.value >= -0.5) {
        Get.snackbar(
          'Aim lower',
          'Point the crosshair at the base of the object (below the horizon).',
          snackPosition: SnackPosition.BOTTOM,
        );
        return;
      }
      baseAngle.value = elevation.value;
      step.value = HdStep.top;
    } else if (step.value == HdStep.top) {
      topAngle.value = elevation.value;
      step.value = HdStep.done;
      _feedback.play(Sfx.beep);
    }
  }

  void reset() {
    baseAngle.value = null;
    topAngle.value = null;
    step.value = HdStep.base;
  }

  void retry() {
    available.value = true;
    _sensor.start();
  }

  String fmt(double? m) =>
      m == null ? '--' : '${toDisplay(m).toStringAsFixed(2)} $unit';

  void save() {
    if (heightM == null) {
      Get.snackbar(
        'Nothing to save',
        'Capture the base and the top first.',
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }
    _history.add(
      toolId: 'height_distance',
      toolName: 'Height & Distance',
      value: 'Height ${fmt(heightM)}',
      details:
          'Distance ${fmt(distanceM)} · base ${baseAngle.value!.toStringAsFixed(1)}°, top ${topAngle.value!.toStringAsFixed(1)}°'
          '${mode.value == HdMode.eyeHeight ? ' · eye height ${fmt(eyeHeightM.value)}' : ''}',
    );
  }

  @override
  void onClose() {
    WidgetsBinding.instance.removeObserver(this);
    _sensor.stop();
    camera?.dispose();
    inputController.dispose();
    super.onClose();
  }
}
