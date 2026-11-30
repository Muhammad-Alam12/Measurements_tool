import 'package:get/get.dart';

import '../../../app/routes/app_routes.dart';
import '../../../core/mixins/keep_awake_mixin.dart';
import '../../../core/services/display_service.dart';
import '../../../core/services/feedback_service.dart';
import '../../../core/services/history_service.dart';

enum RulerUnit { metric, imperial }

class RulerController extends GetxController with KeepAwakeMixin {
  final display = Get.find<DisplayService>();
  final _history = Get.find<HistoryService>();
  final _feedback = Get.find<FeedbackService>();

  /// Marker positions in logical pixels from the top of the ruler area.
  final markerA = 40.0.obs;
  final markerB = 240.0.obs;
  final primary = RulerUnit.metric.obs;
  double _maxY = 600;
  int? _active; // 0 = A, 1 = B
  int _lastMmTick = 0;

  double get pxPerMm => display.pxPerMm.value;
  double get lengthMm => (markerB.value - markerA.value).abs() / pxPerMm;
  double get lengthCm => lengthMm / 10;
  double get lengthIn => lengthMm / 25.4;

  void setBounds(double maxY) {
    _maxY = maxY;
    if (markerB.value > maxY) markerB.value = maxY - 20;
  }

  void onPanStart(double y) {
    final dA = (y - markerA.value).abs();
    final dB = (y - markerB.value).abs();
    _active = dA <= dB ? 0 : 1;
    _move(y);
  }

  void onPanUpdate(double y) => _move(y);
  void onPanEnd() => _active = null;

  void _move(double y) {
    final clamped = y.clamp(0.0, _maxY);
    if (_active == 0) {
      markerA.value = clamped;
    } else if (_active == 1) {
      markerB.value = clamped;
    }
    // Light haptic every whole millimetre for a tactile ruler feel.
    final mm = lengthMm.floor();
    if (mm != _lastMmTick) {
      _lastMmTick = mm;
      if (mm % 10 == 0) _feedback.selection();
    }
  }

  void toggleUnit() => primary.value = primary.value == RulerUnit.metric
      ? RulerUnit.imperial
      : RulerUnit.metric;

  void resetMarkers() {
    markerA.value = 40;
    markerB.value = 240;
  }

  void calibrate() => Get.toNamed(Routes.rulerCalibration);

  void save() => _history.add(
    toolId: 'ruler',
    toolName: 'Smart Ruler',
    value: primary.value == RulerUnit.metric
        ? '${lengthCm.toStringAsFixed(2)} cm'
        : '${lengthIn.toStringAsFixed(3)} in',
    details:
        '${lengthMm.toStringAsFixed(1)} mm · ${lengthIn.toStringAsFixed(3)} in'
        '${display.isCalibrated.value ? '' : ' · uncalibrated'}',
  );
}
