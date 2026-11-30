/// Exponential low-pass filter used to smooth noisy sensor readings.
///
/// `alpha` is the smoothing factor in (0, 1]. Smaller values smooth more
/// but react slower.
class LowPassFilter {
  LowPassFilter({this.alpha = 0.15});

  double alpha;
  double? _value;

  double? get value => _value;

  double filter(double input) {
    final current = _value;
    _value = current == null ? input : current + alpha * (input - current);
    return _value!;
  }

  void reset() => _value = null;
}

/// Three-axis low-pass filter for vector sensors (accelerometer, magnetometer).
class Vector3LowPass {
  Vector3LowPass({double alpha = 0.15})
    : _x = LowPassFilter(alpha: alpha),
      _y = LowPassFilter(alpha: alpha),
      _z = LowPassFilter(alpha: alpha);

  final LowPassFilter _x;
  final LowPassFilter _y;
  final LowPassFilter _z;

  set alpha(double a) {
    _x.alpha = a;
    _y.alpha = a;
    _z.alpha = a;
  }

  (double, double, double) filter(double x, double y, double z) =>
      (_x.filter(x), _y.filter(y), _z.filter(z));

  void reset() {
    _x.reset();
    _y.reset();
    _z.reset();
  }
}

/// Exponential filter for angles in degrees that handles the 359 -> 0 wrap.
class AngleLowPass {
  AngleLowPass({this.alpha = 0.2});

  double alpha;
  double? _value;

  double filter(double degrees) {
    final current = _value;
    if (current == null) {
      _value = degrees;
    } else {
      var diff = degrees - current;
      diff = ((diff + 540) % 360) - 180; // shortest signed difference
      _value = (current + alpha * diff) % 360;
      if (_value! < 0) _value = _value! + 360;
    }
    return _value!;
  }

  void reset() => _value = null;
}
