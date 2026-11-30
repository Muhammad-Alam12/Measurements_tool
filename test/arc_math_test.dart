import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:measurekit/core/constants/tools.dart';
import 'package:measurekit/features/arc/controller/arc_controller.dart';

const eps = 1e-9;

void main() {
  group('ArcResult formulas', () {
    test('semicircle r=10', () {
      final r = ArcResult(10, math.pi);
      expect(r.arcLength, closeTo(10 * math.pi, eps));
      expect(r.chord, closeTo(20, eps));
      expect(r.height, closeTo(10, eps));
      expect(r.diameter, 20);
      expect(r.sectorArea, closeTo(50 * math.pi, eps));
      expect(r.segmentArea, closeTo(50 * math.pi, eps));
      expect(r.degrees, closeTo(180, eps));
    });

    test('quarter circle r=4', () {
      final r = ArcResult(4, math.pi / 2);
      expect(r.arcLength, closeTo(2 * math.pi, eps));
      expect(r.chord, closeTo(4 * math.sqrt2, eps));
      expect(r.height, closeTo(4 - 4 / math.sqrt2, eps));
      expect(r.sectorArea, closeTo(4 * math.pi, eps));
      expect(r.segmentArea, closeTo(4 * math.pi - 8, eps));
    });

    test('full circle r=5', () {
      final r = ArcResult(5, 2 * math.pi);
      expect(r.arcLength, closeTo(r.circumference, eps));
      expect(r.chord, closeTo(0, 1e-9));
      expect(r.height, closeTo(10, eps));
      expect(r.sectorArea, closeTo(25 * math.pi, eps));
      expect(r.segmentArea, closeTo(25 * math.pi, eps));
    });
  });

  group('ArcSolver modes', () {
    test('radius + angle (60°)', () {
      final r = ArcSolver.solve(ArcMode.radiusAngle, 6, 60);
      expect(r.arcLength, closeTo(2 * math.pi, eps));
      expect(r.chord, closeTo(6, eps)); // equilateral triangle
    });

    test('chord + height: minor arc (c=8, h=2 → r=5)', () {
      final r = ArcSolver.solve(ArcMode.chordHeight, 8, 2);
      expect(r.radius, closeTo(5, eps));
      expect(r.chord, closeTo(8, eps));
      expect(r.height, closeTo(2, eps));
      expect(r.degrees, closeTo(2 * math.asin(0.8) * 180 / math.pi, 1e-9));
    });

    test('chord + height: semicircle (c=10, h=5)', () {
      final r = ArcSolver.solve(ArcMode.chordHeight, 10, 5);
      expect(r.radius, closeTo(5, eps));
      expect(r.degrees, closeTo(180, 1e-9));
    });

    test('chord + height: major arc (c=8, h=8 → r=5, >180°)', () {
      final r = ArcSolver.solve(ArcMode.chordHeight, 8, 8);
      expect(r.radius, closeTo(5, eps));
      expect(r.degrees, greaterThan(180));
      expect(r.chord, closeTo(8, 1e-9));
      expect(r.height, closeTo(8, 1e-9));
    });

    test('radius + arc length', () {
      final r = ArcSolver.solve(ArcMode.radiusLength, 10, 5 * math.pi);
      expect(r.degrees, closeTo(90, 1e-9));
    });

    test('chord + radius', () {
      final r = ArcSolver.solve(ArcMode.chordRadius, 10, 5);
      expect(r.degrees, closeTo(180, 1e-6));
      final q = ArcSolver.solve(ArcMode.chordRadius, 5, 5);
      expect(q.degrees, closeTo(60, 1e-9));
    });

    test('round trip: every mode reproduces the same arc', () {
      for (final deg in [1.0, 30.0, 90.0, 135.0, 179.0, 200.0, 300.0]) {
        final ref = ArcSolver.solve(ArcMode.radiusAngle, 7.5, deg);
        final fromCh = ArcSolver.solve(
          ArcMode.chordHeight,
          ref.chord,
          ref.height,
        );
        final fromRl = ArcSolver.solve(
          ArcMode.radiusLength,
          7.5,
          ref.arcLength,
        );
        expect(fromCh.radius, closeTo(7.5, 1e-6), reason: 'c+h at $deg°');
        expect(fromCh.degrees, closeTo(deg, 1e-6), reason: 'c+h at $deg°');
        expect(fromRl.degrees, closeTo(deg, 1e-9), reason: 'r+L at $deg°');
        if (deg <= 180) {
          final fromCr = ArcSolver.solve(ArcMode.chordRadius, ref.chord, 7.5);
          expect(fromCr.degrees, closeTo(deg, 1e-6), reason: 'c+r at $deg°');
        }
      }
    });
  });

  group('ArcSolver invalid input', () {
    void bad(ArcMode m, double a, double b) =>
        expect(() => ArcSolver.solve(m, a, b), throwsArgumentError);

    test('zero, negative, NaN and infinity rejected', () {
      for (final m in ArcMode.values) {
        bad(m, 0, 1);
        bad(m, 1, 0);
        bad(m, -1, 1);
        bad(m, 1, double.nan);
        bad(m, double.infinity, 1);
      }
    });

    test('angle over 360°', () => bad(ArcMode.radiusAngle, 5, 361));
    test(
      'arc longer than circumference',
      () => bad(ArcMode.radiusLength, 1, 7),
    );
    test('chord longer than diameter', () => bad(ArcMode.chordRadius, 11, 5));
    test('exact 360° and exact diameter allowed', () {
      expect(
        ArcSolver.solve(ArcMode.radiusAngle, 5, 360).degrees,
        closeTo(360, eps),
      );
      expect(
        ArcSolver.solve(ArcMode.radiusLength, 1, 2 * math.pi).degrees,
        closeTo(360, 1e-9),
      );
    });
  });

  test('Arc tool is registered on the dashboard', () {
    final t = Tools.byId('arc');
    expect(t.title, 'Arc Measure');
    expect(t.matches('radius'), isTrue);
    expect(t.matches('chord'), isTrue);
  });
}
