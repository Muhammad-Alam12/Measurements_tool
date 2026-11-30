import 'dart:async';

import 'package:get/get.dart';
import 'package:light/light.dart';

import '../../../core/mixins/keep_awake_mixin.dart';
import '../../../core/services/history_service.dart';
import '../../../core/services/sensor_watchdog.dart';
import '../../../core/utils/low_pass_filter.dart';
import '../../../core/utils/running_stats.dart';

/// Reads the Android ambient light sensor (Sensor.TYPE_LIGHT) via `light`.
class LuxController extends GetxController with KeepAwakeMixin {
  final _history = Get.find<HistoryService>();

  final sensorMissing = false.obs;
  final waiting = true.obs;
  final lux = 0.0.obs;
  final paused = false.obs;
  final stats = RunningStats(window: 90);
  final tick = 0.obs; // bumps on every sample to refresh chart/stats

  StreamSubscription<int>? _sub;
  SensorWatchdog? _watchdog;
  final _smooth = LowPassFilter(alpha: 0.3);

  @override
  void onReady() {
    super.onReady();
    start();
  }

  void start() {
    stop();
    sensorMissing.value = false;
    waiting.value = true;
    // The light sensor is "on-change": a static, dark room can be silent for
    // a while, so only declare it missing if nothing arrives within 5 s.
    _watchdog = SensorWatchdog(
      timeout: const Duration(seconds: 5),
      onTimeout: () {
        if (stats.count == 0) sensorMissing.value = true;
      },
    )..start();
    _sub = Light().lightSensorStream.listen(
      (v) {
        _watchdog?.ping();
        waiting.value = false;
        sensorMissing.value = false;
        _add(v.toDouble());
      },
      onError: (_) => sensorMissing.value = true,
      onDone: () {
        if (stats.count == 0) sensorMissing.value = true;
      },
    );
  }

  void stop() {
    _sub?.cancel();
    _sub = null;
    _watchdog?.dispose();
  }

  void _add(double v) {
    if (paused.value) return;
    final s = _smooth.filter(v);
    lux.value = s;
    stats.add(s);
    tick.value++;
  }

  void togglePause() => paused.toggle();

  void resetStats() {
    stats.reset();
    tick.value++;
  }

  String describe(double v) {
    if (v < 1) return 'Dark';
    if (v < 50) return 'Dim / night-time';
    if (v < 200) return 'Living room';
    if (v < 500) return 'Office lighting';
    if (v < 1000) return 'Bright office';
    if (v < 10000) return 'Overcast daylight';
    return 'Daylight';
  }

  void save() => _history.add(
    toolId: 'lux',
    toolName: 'Lux Meter',
    value: '${lux.value.toStringAsFixed(0)} lx',
    details: stats.hasData
        ? 'Min ${stats.min.toStringAsFixed(0)} · Avg ${stats.avg.toStringAsFixed(0)} · Max ${stats.max.toStringAsFixed(0)} lx'
        : null,
  );

  @override
  void onClose() {
    stop();
    super.onClose();
  }
}
