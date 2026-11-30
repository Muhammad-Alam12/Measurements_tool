import 'dart:async';
import 'dart:collection';
import 'dart:math' as math;

import 'package:get/get.dart';
import 'package:sensors_plus/sensors_plus.dart';

import '../../../core/mixins/keep_awake_mixin.dart';
import '../../../core/services/history_service.dart';
import '../../../core/services/sensor_watchdog.dart';
import '../../../core/utils/math_utils.dart';

enum VibAxis { total, x, y, z }

class VibrationController extends GetxController with KeepAwakeMixin {
  final _history = Get.find<HistoryService>();

  static const window = 300; // samples (~6 s at 50 Hz)

  final available = true.obs;
  final running = true.obs;
  final axis = VibAxis.total.obs;
  final current = 0.0.obs; // m/s², gravity removed
  final peak = 0.0.obs;
  final rms = 0.0.obs;
  final frame = 0.obs;
  final Queue<double> samples = Queue<double>();

  StreamSubscription<UserAccelerometerEvent>? _sub;
  SensorWatchdog? _watchdog;
  double _sumSq = 0;

  @override
  void onInit() {
    super.onInit();
    start();
  }

  void start() {
    _sub?.cancel();
    available.value = true;
    _watchdog = SensorWatchdog(onTimeout: () => available.value = false)
      ..start();
    _sub =
        userAccelerometerEventStream(
          samplingPeriod: SensorInterval.gameInterval,
        ).listen(
          (e) {
            _watchdog?.ping();
            if (!running.value) return;
            final v = switch (axis.value) {
              VibAxis.total => MathUtils.magnitude(e.x, e.y, e.z),
              VibAxis.x => e.x,
              VibAxis.y => e.y,
              VibAxis.z => e.z,
            };
            _push(v);
          },
          onError: (_) => available.value = false,
          cancelOnError: true,
        );
  }

  void _push(double v) {
    samples.addLast(v);
    _sumSq += v * v;
    if (samples.length > window) {
      final old = samples.removeFirst();
      _sumSq -= old * old;
    }
    current.value = v;
    if (v.abs() > peak.value) peak.value = v.abs();
    rms.value = math.sqrt(math.max(_sumSq, 0) / samples.length);
    frame.value++;
  }

  void setAxis(VibAxis a) {
    axis.value = a;
    reset();
  }

  void toggle() => running.toggle();

  void reset() {
    samples.clear();
    _sumSq = 0;
    peak.value = 0;
    rms.value = 0;
    frame.value++;
  }

  /// Approximate Modified Mercalli intensity from peak acceleration.
  String get intensity {
    final g = peak.value / MathUtils.g;
    if (g < 0.0017) return 'I · Not felt';
    if (g < 0.014) return 'II–III · Weak';
    if (g < 0.039) return 'IV · Light';
    if (g < 0.092) return 'V · Moderate';
    if (g < 0.18) return 'VI · Strong';
    if (g < 0.34) return 'VII · Very strong';
    if (g < 0.65) return 'VIII · Severe';
    return 'IX+ · Violent';
  }

  void save() => _history.add(
    toolId: 'vibration',
    toolName: 'Vibration Meter',
    value: 'Peak ${peak.value.toStringAsFixed(3)} m/s²',
    details: 'RMS ${rms.value.toStringAsFixed(3)} m/s² · $intensity',
  );

  @override
  void onClose() {
    _sub?.cancel();
    _watchdog?.dispose();
    super.onClose();
  }
}
