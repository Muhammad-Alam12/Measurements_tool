import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:measurekit/features/arc/controller/arc_controller.dart';

void main() {
  test('semicircle r=10', () {
    final r = ArcResult(10, math.pi);
    expect(r.arcLength, closeTo(31.4159, 1e-3));
    expect(r.chord, closeTo(20, 1e-9));
    expect(r.height, closeTo(10, 1e-9));
    expect(r.segmentArea, closeTo(157.0796, 1e-3));
  });
}
