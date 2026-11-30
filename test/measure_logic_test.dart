import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:measurekit/core/utils/formatters.dart';
import 'package:measurekit/core/utils/low_pass_filter.dart';
import 'package:measurekit/core/utils/math_utils.dart';
import 'package:measurekit/core/utils/running_stats.dart';
import 'package:measurekit/features/unit_converter/controller/unit_definitions.dart';

void main() {
  const g = MathUtils.g;

  group('MathUtils tilt', () {
    test('flat phone has zero roll/pitch/tilt', () {
      expect(MathUtils.roll(0, 0, g), closeTo(0, 1e-9));
      expect(MathUtils.pitch(0, 0, g), closeTo(0, 1e-9));
      expect(MathUtils.totalTilt(0, 0, g), closeTo(0, 1e-9));
    });

    test('30 degree roll', () {
      final a = MathUtils.degToRad(30);
      expect(
        MathUtils.roll(g * math.sin(a), 0, g * math.cos(a)),
        closeTo(30, 1e-6),
      );
    });

    test('upright phone: camera at horizon, edge deviation 0', () {
      expect(MathUtils.cameraElevation(0, g, 0), closeTo(0, 1e-9));
      expect(MathUtils.edgeDeviation(0, g), closeTo(0, 1e-9));
      // Landscape (resting on long edge) is also level.
      expect(MathUtils.edgeDeviation(g, 0), closeTo(0, 1e-9));
    });

    test('camera pointing down 45 degrees', () {
      final a = MathUtils.degToRad(45);
      // Screen tilted up toward the sky: up-vector gains +z.
      expect(
        MathUtils.cameraElevation(0, g * math.cos(a), g * math.sin(a)),
        closeTo(-45, 1e-6),
      );
    });

    test('angle wrap helpers', () {
      expect(MathUtils.angleDiff(350, 10), closeTo(20, 1e-9));
      expect(MathUtils.angleDiff(10, 350), closeTo(-20, 1e-9));
      expect(MathUtils.norm360(-30), closeTo(330, 1e-9));
    });
  });

  group('Filters & stats', () {
    test('low-pass converges', () {
      final f = LowPassFilter(alpha: 0.5);
      double v = 0;
      for (var i = 0; i < 30; i++) {
        v = f.filter(10);
      }
      expect(v, closeTo(10, 1e-6));
    });

    test('angle low-pass across north', () {
      final f = AngleLowPass(alpha: 0.5);
      f.filter(350);
      final v = f.filter(10);
      expect(v, closeTo(0, 1e-6));
    });

    test('running stats', () {
      final s = RunningStats(window: 3)
        ..add(1)
        ..add(2)
        ..add(3)
        ..add(4);
      expect(s.min, 1);
      expect(s.max, 4);
      expect(s.avg, 2.5);
      expect(s.samples, [2, 3, 4]);
    });
  });

  group('Unit converter', () {
    UnitDef find(String cat, String sym) => UnitData.categories
        .firstWhere((c) => c.name == cat)
        .units
        .firstWhere((u) => u.symbol == sym);
    double conv(String cat, String a, String b, double v) =>
        find(cat, b).fromBase(find(cat, a).toBase(v));

    test(
      'length',
      () => expect(conv('Length', 'in', 'cm', 1), closeTo(2.54, 1e-9)),
    );
    test('temperature', () {
      expect(conv('Temperature', '°C', '°F', 100), closeTo(212, 1e-9));
      expect(conv('Temperature', '°F', 'K', 32), closeTo(273.15, 1e-9));
    });
    test(
      'angle',
      () => expect(conv('Angle', 'rad', '°', math.pi), closeTo(180, 1e-9)),
    );
    test(
      'speed',
      () => expect(conv('Speed', 'km/h', 'm/s', 36), closeTo(10, 1e-9)),
    );
    test(
      'area marla',
      () => expect(conv('Area', 'kanal', 'marla', 1), closeTo(20, 1e-6)),
    );
    test('format', () => expect(Fmt.smart(2.5400000), '2.54'));
  });

  test('slope: 1:12 ramp is 8.33% grade and 4.76 degrees', () {
    final deg = MathUtils.radToDeg(math.atan(1 / 12));
    expect(deg, closeTo(4.76, 0.01));
    expect(math.tan(MathUtils.degToRad(deg)) * 100, closeTo(8.33, 0.01));
  });
}
