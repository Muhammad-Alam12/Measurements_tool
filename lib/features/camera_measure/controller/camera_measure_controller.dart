import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:permission_handler/permission_handler.dart';

import '../../../core/ads/ads_service.dart';
import '../../../core/mixins/keep_awake_mixin.dart';
import '../../../core/services/camera_helper.dart';
import '../../../core/services/feedback_service.dart';
import '../../../core/services/history_service.dart';
import '../../../core/services/permission_service.dart';
import '../../../core/services/settings_service.dart';
import 'measure_geometry.dart';

export 'measure_geometry.dart';

/// What a tap on the photo does.
enum TapTarget { reference, shape }

class CameraMeasureController extends GetxController
    with KeepAwakeMixin, WidgetsBindingObserver {
  CameraMeasureController({this.useCamera = true});

  /// False in tests: no camera is opened and taps work on a blank view.
  final bool useCamera;

  final _history = Get.find<HistoryService>();
  final _feedback = Get.find<FeedbackService>();
  final _settings = Get.find<SettingsService>();

  final permission = PermState.checking.obs;
  final cameraReady = false.obs;
  final cameraError = RxnString();
  final frozen = false.obs;
  final capturedPath = RxnString();
  CameraController? camera;

  final shape = MeasureShape.line.obs;
  final target = TapTarget.reference.obs;
  final reference = ReferenceObject.card.obs;
  final customRefMm = RxnDouble();
  final unit = 'cm'.obs;

  /// Points normalised to the overlay (0..1).
  final refPoints = <Offset>[].obs;
  final points = <Offset>[].obs;

  Size _size = const Size(1, 1);
  int? _dragIndex;
  bool _dragRef = false;

  @override
  void onInit() {
    super.onInit();
    unit.value = _settings.metric.value ? 'cm' : 'in';
    if (useCamera) WidgetsBinding.instance.addObserver(this);
  }

  @override
  void onReady() {
    super.onReady();
    if (useCamera) {
      requestAndStart();
    } else {
      permission.value = PermState.granted;
    }
  }

  Future<void> requestAndStart() async {
    permission.value = await Get.find<PermissionService>().request(
      Permission.camera,
    );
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

  Future<void> toggleFreeze() async {
    _feedback.medium();
    if (frozen.value) {
      frozen.value = false;
      capturedPath.value = null;
      if (!useCamera) return;
      if (camera == null) {
        await _startCamera();
      } else {
        await camera!.resumePreview();
      }
      return;
    }
    final c = camera;
    if (c != null && c.value.isInitialized) {
      try {
        final file = await c.takePicture();
        capturedPath.value = file.path;
      } catch (_) {
        await c.pausePreview();
      }
    }
    frozen.value = true;
    AdsService.maybe?.showInterstitial(AdsService.placementCameraCapture);
  }

  // ---- geometry -------------------------------------------------------

  void setSize(Size s) => _size = s;
  Offset _px(Offset n) => Offset(n.dx * _size.width, n.dy * _size.height);
  Offset _norm(Offset p) => Offset(
    (p.dx / _size.width).clamp(0.0, 1.0),
    (p.dy / _size.height).clamp(0.0, 1.0),
  );

  List<Offset> get refPx => refPoints.map(_px).toList();
  List<Offset> get pointsPx => points.map(_px).toList();

  double? get referenceMm => reference.value == ReferenceObject.custom
      ? customRefMm.value
      : reference.value.millimetres;

  /// Millimetres per pixel, or null until the reference is set.
  double? get mmPerPx {
    final mm = referenceMm;
    if (refPoints.length < 2 || mm == null || mm <= 0) return null;
    final px = (_px(refPoints[1]) - _px(refPoints[0])).distance;
    if (px < 4) return null;
    return MeasureGeometry.scale(px, mm);
  }

  bool get calibrated => mmPerPx != null;

  ShapeMeasurement? get measurement {
    final k = mmPerPx;
    if (k == null) return null;
    return MeasureGeometry.measure(shape.value, pointsPx, k);
  }

  // ---- interaction ----------------------------------------------------

  void setShape(MeasureShape s) {
    if (s == shape.value) return;
    shape.value = s;
    points.clear();
    target.value = calibrated ? TapTarget.shape : TapTarget.reference;
    _feedback.light();
  }

  void setTarget(TapTarget t) => target.value = t;
  void setUnit(String u) => unit.value = u;

  void setReference(ReferenceObject r, {double? customMm}) {
    reference.value = r;
    if (r == ReferenceObject.custom) customRefMm.value = customMm;
    refPoints.refresh();
    points.refresh();
  }

  void onTap(Offset p) {
    final n = _norm(p);
    if (target.value == TapTarget.reference) {
      if (refPoints.length >= 2) refPoints.clear();
      refPoints.add(n);
      if (refPoints.length == 2 && referenceMm != null) {
        target.value = TapTarget.shape;
      }
    } else {
      final max = shape.value.maxPoints;
      if (max != null && points.length >= max) points.clear();
      points.add(n);
    }
    _feedback.selection();
  }

  /// Starts dragging the nearest point within reach; returns true if one was
  /// picked so the view can tell a drag from a tap.
  bool onPanStart(Offset p) {
    var best = double.infinity;
    _dragIndex = null;
    _dragRef = false;
    for (var i = 0; i < refPoints.length; i++) {
      final d = (_px(refPoints[i]) - p).distance;
      if (d < best) {
        best = d;
        _dragIndex = i;
        _dragRef = true;
      }
    }
    for (var i = 0; i < points.length; i++) {
      final d = (_px(points[i]) - p).distance;
      if (d < best) {
        best = d;
        _dragIndex = i;
        _dragRef = false;
      }
    }
    if (best > 48) _dragIndex = null;
    return _dragIndex != null;
  }

  void onPanUpdate(Offset p) {
    final i = _dragIndex;
    if (i == null) return;
    if (_dragRef) {
      refPoints[i] = _norm(p);
    } else {
      points[i] = _norm(p);
    }
  }

  void onPanEnd() => _dragIndex = null;

  void undo() {
    if (target.value == TapTarget.shape && points.isNotEmpty) {
      points.removeLast();
    } else if (refPoints.isNotEmpty) {
      refPoints.removeLast();
      target.value = TapTarget.reference;
    }
    _feedback.light();
  }

  void clearAll() {
    points.clear();
    refPoints.clear();
    target.value = TapTarget.reference;
    _feedback.medium();
  }

  // ---- output ---------------------------------------------------------

  String len(double mm) => MeasureUnits.length(mm, unit.value);
  String area(double mm2) => MeasureUnits.area(mm2, unit.value);

  /// Main readout line, e.g. "L = 42.10 cm".
  String? get headline {
    final m = measurement;
    if (m == null) return null;
    return switch (shape.value) {
      MeasureShape.line => 'L = ${len(m.total!)}',
      MeasureShape.path => 'P = ${len(m.total!)}',
      MeasureShape.polygon || MeasureShape.rectangle => 'S = ${area(m.area!)}',
      MeasureShape.circle => 'R = ${len(m.radius!)}',
    };
  }

  /// Secondary readout line.
  String? get detail {
    final m = measurement;
    if (m == null) return null;
    return switch (shape.value) {
      MeasureShape.line => null,
      MeasureShape.path => '${m.segments.length} segments',
      MeasureShape.polygon ||
      MeasureShape.rectangle => 'P = ${len(m.perimeter!)}',
      MeasureShape.circle =>
        'D = ${len(m.radius! * 2)} · S = ${area(m.area!)} · '
            'C = ${len(m.perimeter!)}',
    };
  }

  String get status {
    if (!calibrated) {
      if (referenceMm == null) return 'Enter the custom reference length.';
      return refPoints.isEmpty
          ? 'Step 1: tap one end of the ${reference.value.label.split(' (').first}.'
          : 'Step 1: tap the other end of the reference.';
    }
    if (measurement == null) return 'Step 2: ${shape.value.hint}';
    return 'Drag any point to fine-tune.';
  }

  Future<void> save() async {
    final h = headline;
    if (h == null) {
      Get.snackbar(
        'Nothing to save',
        'Set the reference and draw a shape first.',
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }
    final d = detail;
    await _history.add(
      toolId: 'camera_measure',
      toolName: 'Camera Measure',
      value: h,
      details:
          '${shape.value.label}${d == null ? '' : ' · $d'} · '
          'ref ${reference.value.label}',
    );
    _feedback.medium();
  }

  @override
  void onClose() {
    if (useCamera) WidgetsBinding.instance.removeObserver(this);
    camera?.dispose();
    super.onClose();
  }
}
