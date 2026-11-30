import 'dart:async';

import 'package:get/get.dart';
import 'package:sensors_plus/sensors_plus.dart';

import '../../../core/mixins/keep_awake_mixin.dart';
import '../../../core/services/feedback_service.dart';
import '../../../core/services/history_service.dart';
import '../../../core/services/sensor_watchdog.dart';
import '../../../core/services/storage_service.dart';
import '../../../core/utils/low_pass_filter.dart';
import '../../../core/utils/math_utils.dart';
import '../../../core/utils/running_stats.dart';

class MagnetometerController extends GetxController with KeepAwakeMixin {
  final _storage = Get.find<StorageService>();
  final _history = Get.find<HistoryService>();
  final _feedback = Get.find<FeedbackService>();

  final available = true.obs;
  final x = 0.0.obs, y = 0.0.obs, z = 0.0.obs;
  final magnitude = 0.0.obs;
  final baseline = RxnDouble();
  final threshold = 80.0.obs;
  final alarmOn = true.obs;
  final alarm = false.obs;
  final stats = RunningStats(window: 150);
  final tick = 0.obs;

  StreamSubscription<MagnetometerEvent>? _sub;
  SensorWatchdog? _watchdog;
  final _filter = Vector3LowPass(alpha: 0.25);
  Timer? _beepTimer;

  /// Field relative to the calibrated baseline (or absolute if none).
  double get delta => baseline.value == null
      ? magnitude.value
      : (magnitude.value - baseline.value!);

  @override
  void onInit() {
    super.onInit();
    threshold.value = _storage.readDouble(StorageKeys.magnetThreshold) ?? 80;
    start();
  }

  void start() {
    _sub?.cancel();
    available.value = true;
    _watchdog = SensorWatchdog(onTimeout: () => available.value = false)
      ..start();
    _sub = magnetometerEventStream(samplingPeriod: SensorInterval.uiInterval)
        .listen(
          (e) {
            _watchdog?.ping();
            final (fx, fy, fz) = _filter.filter(e.x, e.y, e.z);
            x.value = fx;
            y.value = fy;
            z.value = fz;
            magnitude.value = MathUtils.magnitude(fx, fy, fz);
            stats.add(magnitude.value);
            tick.value++;
            _checkAlarm();
          },
          onError: (_) => available.value = false,
          cancelOnError: true,
        );
  }

  void _checkAlarm() {
    final over = alarmOn.value && magnitude.value >= threshold.value;
    if (over && !alarm.value) {
      alarm.value = true;
      _beepTimer?.cancel();
      _beepTimer = Timer.periodic(
        const Duration(milliseconds: 100),
        (_) => _beep(),
      );
    } else if (!over && alarm.value) {
      alarm.value = false;
      _beepTimer?.cancel();
    }
  }

  // Beep faster the stronger the field (Geiger-counter style).
  int _ticks = 0;
  void _beep() {
    _ticks++;
    final excess = (magnitude.value - threshold.value).clamp(0, 400);
    final every = (8 - excess / 50).clamp(1, 8).round();
    if (_ticks % every == 0) {
      _feedback.play(Sfx.alert);
      _feedback.light();
    }
  }

  void setThreshold(double v) {
    threshold.value = v;
    _storage.write(StorageKeys.magnetThreshold, v);
  }

  void calibrateBaseline() {
    baseline.value = magnitude.value;
    _feedback.medium();
  }

  void clearBaseline() => baseline.value = null;

  void toggleAlarm() {
    alarmOn.toggle();
    if (!alarmOn.value) {
      alarm.value = false;
      _beepTimer?.cancel();
    }
  }

  void resetStats() {
    stats.reset();
    tick.value++;
  }

  void save() => _history.add(
    toolId: 'magnetometer',
    toolName: 'Metal Detector',
    value: '${magnitude.value.toStringAsFixed(1)} µT',
    details:
        'X ${x.value.toStringAsFixed(1)} · Y ${y.value.toStringAsFixed(1)} · Z ${z.value.toStringAsFixed(1)} µT'
        '${baseline.value != null ? ' · Δ ${delta.toStringAsFixed(1)} µT' : ''}',
  );

  @override
  void onClose() {
    _sub?.cancel();
    _watchdog?.dispose();
    _beepTimer?.cancel();
    super.onClose();
  }
}
