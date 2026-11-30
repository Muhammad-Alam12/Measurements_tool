import 'dart:async';

import 'package:sensors_plus/sensors_plus.dart';

import '../utils/low_pass_filter.dart';
import 'sensor_watchdog.dart';

/// Gravity vector from the accelerometer, smoothed with a low-pass filter.
///
/// Used by every tilt-based tool (inclinometer, slope, level, plumb bob,
/// height finder). Reports `onUnavailable` if no sample arrives in time.
class TiltSensor {
  TiltSensor({
    required this.onData,
    required this.onUnavailable,
    double alpha = 0.12,
    this.samplingPeriod = SensorInterval.gameInterval,
  }) : _filter = Vector3LowPass(alpha: alpha);

  final void Function(double x, double y, double z) onData;
  final void Function() onUnavailable;
  final Duration samplingPeriod;
  final Vector3LowPass _filter;
  StreamSubscription<AccelerometerEvent>? _sub;
  SensorWatchdog? _watchdog;

  set alpha(double a) => _filter.alpha = a;

  void start() {
    stop();
    _filter.reset();
    _watchdog = SensorWatchdog(onTimeout: onUnavailable)..start();
    _sub = accelerometerEventStream(samplingPeriod: samplingPeriod).listen(
      (e) {
        _watchdog?.ping();
        final (x, y, z) = _filter.filter(e.x, e.y, e.z);
        onData(x, y, z);
      },
      onError: (_) => onUnavailable(),
      cancelOnError: true,
    );
  }

  void stop() {
    _sub?.cancel();
    _sub = null;
    _watchdog?.dispose();
  }
}
