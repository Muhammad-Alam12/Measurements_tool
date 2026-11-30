import 'package:get/get.dart';

import '../../../core/mixins/keep_awake_mixin.dart';
import '../../../core/services/feedback_service.dart';
import '../../../core/services/history_service.dart';
import '../../../core/services/storage_service.dart';
import '../../../core/services/tilt_sensor.dart';
import '../../../core/utils/math_utils.dart';

class InclinometerController extends GetxController with KeepAwakeMixin {
  final _storage = Get.find<StorageService>();
  final _history = Get.find<HistoryService>();
  final _feedback = Get.find<FeedbackService>();
  late final TiltSensor _sensor;

  final available = true.obs;
  final hold = false.obs;

  /// Tilt around the device Y axis (left/right edge), degrees.
  final xAngle = 0.0.obs;

  /// Tilt around the device X axis (top/bottom edge), degrees.
  final yAngle = 0.0.obs;

  /// Angle of the phone's long edge from vertical when held upright.
  final edgeAngle = 0.0.obs;

  /// Total tilt of the screen from horizontal.
  final total = 0.0.obs;

  /// Smoothing strength 0 (raw) .. 1 (very smooth).
  final smoothing = 0.6.obs;

  double _offX = 0, _offY = 0;

  @override
  void onInit() {
    super.onInit();
    _offX = _storage.readDouble(StorageKeys.inclinoOffsetRoll) ?? 0;
    _offY = _storage.readDouble(StorageKeys.inclinoOffsetPitch) ?? 0;
    _sensor = TiltSensor(
      onData: _onData,
      onUnavailable: () => available.value = false,
    );
    _applySmoothing();
    _sensor.start();
  }

  void _onData(double x, double y, double z) {
    if (hold.value) return;
    xAngle.value = MathUtils.roll(x, y, z) - _offX;
    yAngle.value = MathUtils.pitch(x, y, z) - _offY;
    total.value = MathUtils.totalTilt(x, y, z);
    edgeAngle.value = MathUtils.screenRotation(x, y);
  }

  void setSmoothing(double v) {
    smoothing.value = v;
    _applySmoothing();
  }

  // Map 0..1 smoothing to an alpha of 0.6 (fast) .. 0.03 (very smooth).
  void _applySmoothing() => _sensor.alpha = 0.6 - smoothing.value * 0.57;

  void toggleHold() {
    hold.toggle();
    _feedback.medium();
  }

  Future<void> zero() async {
    _offX += xAngle.value;
    _offY += yAngle.value;
    await _storage.write(StorageKeys.inclinoOffsetRoll, _offX);
    await _storage.write(StorageKeys.inclinoOffsetPitch, _offY);
    _feedback.heavy();
    Get.snackbar(
      'Zeroed',
      'Current position is now 0°',
      snackPosition: SnackPosition.BOTTOM,
    );
  }

  Future<void> resetZero() async {
    _offX = 0;
    _offY = 0;
    await _storage.remove(StorageKeys.inclinoOffsetRoll);
    await _storage.remove(StorageKeys.inclinoOffsetPitch);
  }

  void retry() {
    available.value = true;
    _sensor.start();
  }

  void save() => _history.add(
    toolId: 'inclinometer',
    toolName: 'Inclinometer',
    value:
        'X ${xAngle.value.toStringAsFixed(1)}° · Y ${yAngle.value.toStringAsFixed(1)}°',
    details:
        'Total tilt ${total.value.toStringAsFixed(1)}° · Edge ${edgeAngle.value.toStringAsFixed(1)}°',
  );

  @override
  void onClose() {
    _sensor.stop();
    super.onClose();
  }
}
