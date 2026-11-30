import 'dart:async';

/// Detects sensors that are missing or silent. Call [ping] on every event;
/// if nothing arrives within [timeout], [onTimeout] fires once.
class SensorWatchdog {
  SensorWatchdog({
    required this.onTimeout,
    this.timeout = const Duration(seconds: 3),
  });

  final void Function() onTimeout;
  final Duration timeout;
  Timer? _timer;
  bool _gotEvent = false;

  void start() {
    _gotEvent = false;
    _timer?.cancel();
    _timer = Timer(timeout, () {
      if (!_gotEvent) onTimeout();
    });
  }

  void ping() {
    if (_gotEvent) return;
    _gotEvent = true;
    _timer?.cancel();
  }

  void dispose() => _timer?.cancel();
}
