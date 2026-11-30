import 'dart:math' as math;

/// Geometry helpers shared by the tilt-based tools.
///
/// Android accelerometer convention:
/// device lying flat, screen up => (x, y, z) ~ (0, 0, +9.81). Raising the
/// right edge makes x positive, raising the top edge makes y positive.
class MathUtils {
  MathUtils._();

  static const double g = 9.80665;

  static double radToDeg(double r) => r * 180 / math.pi;
  static double degToRad(double d) => d * math.pi / 180;

  /// Normalises an angle to [0, 360).
  static double norm360(double deg) {
    final v = deg % 360;
    return v < 0 ? v + 360 : v;
  }

  /// Shortest signed difference `to - from` in (-180, 180].
  static double angleDiff(double from, double to) {
    return ((to - from + 540) % 360) - 180;
  }

  /// Roll: tilt around the device Y axis (left/right), degrees.
  static double roll(double x, double y, double z) =>
      radToDeg(math.atan2(x, math.sqrt(y * y + z * z)));

  /// Pitch: tilt around the device X axis (top/bottom), degrees.
  static double pitch(double x, double y, double z) =>
      radToDeg(math.atan2(y, math.sqrt(x * x + z * z)));

  /// Angle between the screen normal and vertical (0 = flat), degrees.
  static double totalTilt(double x, double y, double z) =>
      radToDeg(math.atan2(math.sqrt(x * x + y * y), z));

  /// Rotation of the device in the screen plane when held upright.
  /// 0 = perfectly upright in portrait; positive = rotated counter-clockwise.
  static double screenRotation(double x, double y) =>
      radToDeg(math.atan2(x, y));

  /// Deviation of [screenRotation] from the nearest multiple of 90 degrees,
  /// i.e. how far any phone edge is from true level/plumb.
  static double edgeDeviation(double x, double y) {
    final a = screenRotation(x, y);
    return a - 90 * (a / 90).roundToDouble();
  }

  /// Elevation of the rear-camera axis above the horizon, degrees.
  /// 0 = camera pointing at the horizon, negative = pointing down.
  static double cameraElevation(double x, double y, double z) {
    final mag = math.sqrt(x * x + y * y + z * z);
    if (mag == 0) return 0;
    return radToDeg(math.asin((-z / mag).clamp(-1.0, 1.0)));
  }

  static double magnitude(double x, double y, double z) =>
      math.sqrt(x * x + y * y + z * z);
}
