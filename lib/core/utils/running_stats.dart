import 'dart:collection';
import 'dart:math' as math;

/// Tracks min / avg / max and keeps a fixed-size window for live charts.
class RunningStats {
  RunningStats({this.window = 120});

  final int window;
  final Queue<double> _samples = Queue<double>();

  double min = double.infinity;
  double max = double.negativeInfinity;
  double _sum = 0;
  int _count = 0;

  int get count => _count;
  double get avg => _count == 0 ? 0 : _sum / _count;
  bool get hasData => _count > 0;
  List<double> get samples => List.unmodifiable(_samples);

  void add(double v) {
    if (v.isNaN || v.isInfinite) return;
    min = math.min(min, v);
    max = math.max(max, v);
    _sum += v;
    _count++;
    _samples.addLast(v);
    while (_samples.length > window) {
      _samples.removeFirst();
    }
  }

  void reset() {
    min = double.infinity;
    max = double.negativeInfinity;
    _sum = 0;
    _count = 0;
    _samples.clear();
  }
}
