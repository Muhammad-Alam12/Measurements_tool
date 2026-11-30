import 'dart:math' as math;
import 'dart:ui';

/// Shapes the Camera Measure tool can draw on a photo.
enum MeasureShape { line, path, polygon, rectangle, circle }

extension MeasureShapeX on MeasureShape {
  String get label => switch (this) {
    MeasureShape.line => 'Line',
    MeasureShape.path => 'Path',
    MeasureShape.polygon => 'Area',
    MeasureShape.rectangle => 'Rectangle',
    MeasureShape.circle => 'Circle',
  };

  /// Points the shape needs before it shows a result.
  int get minPoints => switch (this) {
    MeasureShape.line => 2,
    MeasureShape.path => 2,
    MeasureShape.polygon => 3,
    MeasureShape.rectangle => 4,
    MeasureShape.circle => 2,
  };

  /// Most points the shape takes (null = unlimited).
  int? get maxPoints => switch (this) {
    MeasureShape.line => 2,
    MeasureShape.path => null,
    MeasureShape.polygon => null,
    MeasureShape.rectangle => 4,
    MeasureShape.circle => 2,
  };

  bool get closed =>
      this == MeasureShape.polygon || this == MeasureShape.rectangle;

  String get hint => switch (this) {
    MeasureShape.line => 'Tap the two ends of what you measure.',
    MeasureShape.path => 'Tap along the path, point by point.',
    MeasureShape.polygon => 'Tap each corner of the area (3 or more).',
    MeasureShape.rectangle => 'Tap the 4 corners in order.',
    MeasureShape.circle => 'Tap the centre, then a point on the edge.',
  };
}

/// Known objects used to set the scale of a photo.
enum ReferenceObject { card, a4Long, a4Short, custom }

extension ReferenceObjectX on ReferenceObject {
  String get label => switch (this) {
    ReferenceObject.card => 'Bank / ID card (long side)',
    ReferenceObject.a4Long => 'A4 paper (long side)',
    ReferenceObject.a4Short => 'A4 paper (short side)',
    ReferenceObject.custom => 'Custom length',
  };

  /// Real length in millimetres (null for custom).
  double? get millimetres => switch (this) {
    ReferenceObject.card => 85.60,
    ReferenceObject.a4Long => 297.0,
    ReferenceObject.a4Short => 210.0,
    ReferenceObject.custom => null,
  };
}

/// Result of one measured shape, all lengths in millimetres.
class ShapeMeasurement {
  const ShapeMeasurement({
    required this.segments,
    this.total,
    this.perimeter,
    this.area,
    this.radius,
  });

  /// Length of each drawn segment (or the radius for a circle).
  final List<double> segments;

  /// Total length of a line or path.
  final double? total;
  final double? perimeter;

  /// Area in square millimetres.
  final double? area;
  final double? radius;
}

/// Pure geometry behind the Camera Measure tool. Points are in pixels.
class MeasureGeometry {
  MeasureGeometry._();

  /// Millimetres per pixel from a reference drawn [refPx] pixels long that is
  /// [refMm] millimetres in reality.
  static double scale(double refPx, double refMm) {
    if (refPx <= 0) throw ArgumentError('Reference line has no length.');
    if (refMm <= 0) throw ArgumentError('Reference length must be above 0.');
    return refMm / refPx;
  }

  static double polygonArea(List<Offset> pts) {
    var s = 0.0;
    for (var i = 0; i < pts.length; i++) {
      final a = pts[i];
      final b = pts[(i + 1) % pts.length];
      s += a.dx * b.dy - b.dx * a.dy;
    }
    return s.abs() / 2;
  }

  static List<double> segmentLengths(List<Offset> pts, {bool closed = false}) {
    final out = <double>[];
    for (var i = 0; i + 1 < pts.length; i++) {
      out.add((pts[i + 1] - pts[i]).distance);
    }
    if (closed && pts.length > 2) out.add((pts.first - pts.last).distance);
    return out;
  }

  /// Measures [pts] (pixels) as [shape] using [mmPerPx]. Returns null until
  /// the shape has enough points.
  static ShapeMeasurement? measure(
    MeasureShape shape,
    List<Offset> pts,
    double mmPerPx,
  ) {
    if (pts.length < shape.minPoints) return null;
    final k = mmPerPx;
    switch (shape) {
      case MeasureShape.line:
      case MeasureShape.path:
        final segs = segmentLengths(pts).map((s) => s * k).toList();
        return ShapeMeasurement(
          segments: segs,
          total: segs.fold<double>(0, (a, b) => a + b),
        );
      case MeasureShape.polygon:
      case MeasureShape.rectangle:
        final segs = segmentLengths(
          pts,
          closed: true,
        ).map((s) => s * k).toList();
        return ShapeMeasurement(
          segments: segs,
          perimeter: segs.fold<double>(0, (a, b) => a + b),
          area: polygonArea(pts) * k * k,
        );
      case MeasureShape.circle:
        final r = (pts[1] - pts[0]).distance * k;
        return ShapeMeasurement(
          segments: [r],
          radius: r,
          perimeter: 2 * math.pi * r,
          area: math.pi * r * r,
        );
    }
  }
}

/// Length units offered by the tool.
class MeasureUnits {
  MeasureUnits._();

  static const all = ['mm', 'cm', 'm', 'in', 'ft'];

  static double perMm(String unit) => switch (unit) {
    'mm' => 1,
    'cm' => 0.1,
    'm' => 0.001,
    'in' => 1 / 25.4,
    'ft' => 1 / 304.8,
    _ => throw ArgumentError('Unknown unit $unit'),
  };

  static String length(double mm, String unit) {
    final v = mm * perMm(unit);
    return '${_fmt(v)} $unit';
  }

  static String area(double mm2, String unit) {
    final f = perMm(unit);
    final v = mm2 * f * f;
    return '${_fmt(v)} $unit²';
  }

  static String _fmt(double v) {
    final a = v.abs();
    if (a >= 1000) return v.toStringAsFixed(0);
    if (a >= 100) return v.toStringAsFixed(1);
    if (a >= 1) return v.toStringAsFixed(2);
    return v.toStringAsFixed(3);
  }
}
