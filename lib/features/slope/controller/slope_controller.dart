import 'dart:math' as math;

import 'package:get/get.dart';

import '../../../core/mixins/keep_awake_mixin.dart';
import '../../../core/services/feedback_service.dart';
import '../../../core/services/history_service.dart';
import '../../../core/services/storage_service.dart';
import '../../../core/services/tilt_sensor.dart';
import '../../../core/utils/math_utils.dart';

class SlopeController extends GetxController with KeepAwakeMixin {
  final _storage = Get.find<StorageService>();
  final _history = Get.find<HistoryService>();
  final _feedback = Get.find<FeedbackService>();
  late final TiltSensor _sensor;

  final available = true.obs;
  final hold = false.obs;

  /// Maximum slope of the surface, degrees.
  final degrees = 0.0.obs;

  /// Slope along the phone's long axis and short axis (signed), degrees.
  final alongLength = 0.0.obs;
  final alongWidth = 0.0.obs;

  /// Direction of steepest descent on screen, radians (for the arrow).
  final downhill = 0.0.obs;

  double _offX = 0, _offY = 0;

  double get percent => math.tan(MathUtils.degToRad(degrees.value)) * 100;

  /// Run per unit rise: 1 : ratio.
  double get ratio {
    final t = math.tan(MathUtils.degToRad(degrees.value));
    return t <= 0.0001 ? double.infinity : 1 / t;
  }

  String get ratioText => ratio.isInfinite
      ? '1 : ∞'
      : '1 : ${ratio.toStringAsFixed(ratio < 10 ? 2 : 1)}';

  @override
  void onInit() {
    super.onInit();
    _offX = _storage.readDouble(StorageKeys.slopeOffsetX) ?? 0;
    _offY = _storage.readDouble(StorageKeys.slopeOffsetY) ?? 0;
    _sensor = TiltSensor(
      onData: _onData,
      onUnavailable: () => available.value = false,
      alpha: 0.08,
    )..start();
  }

  void _onData(double x, double y, double z) {
    if (hold.value) return;
    // Projected angles on each axis; tan(slope) = sqrt(tan²ax + tan²ay).
    final ax = MathUtils.radToDeg(math.atan2(x, z)) - _offX;
    final ay = MathUtils.radToDeg(math.atan2(y, z)) - _offY;
    final tx = math.tan(MathUtils.degToRad(ax));
    final ty = math.tan(MathUtils.degToRad(ay));
    degrees.value = MathUtils.radToDeg(math.atan(math.sqrt(tx * tx + ty * ty)));
    alongWidth.value = ax;
    alongLength.value = ay;
    // Downhill arrow rotation (clockwise from screen-up). Raised right edge
    // (x>0) → points left; raised top (y>0) → points down the screen.
    downhill.value = math.atan2(-tx, -ty);
  }

  void toggleHold() {
    hold.toggle();
    _feedback.medium();
  }

  Future<void> zero() async {
    _offX += alongWidth.value;
    _offY += alongLength.value;
    await _storage.write(StorageKeys.slopeOffsetX, _offX);
    await _storage.write(StorageKeys.slopeOffsetY, _offY);
    _feedback.heavy();
  }

  Future<void> resetZero() async {
    _offX = 0;
    _offY = 0;
    await _storage.remove(StorageKeys.slopeOffsetX);
    await _storage.remove(StorageKeys.slopeOffsetY);
  }

  void retry() {
    available.value = true;
    _sensor.start();
  }

  void save() => _history.add(
    toolId: 'slope',
    toolName: 'Slope Angle',
    value: '${degrees.value.toStringAsFixed(1)}°',
    details: 'Grade ${percent.toStringAsFixed(1)}% · Ratio $ratioText',
  );

  @override
  void onClose() {
    _sensor.stop();
    super.onClose();
  }
}
