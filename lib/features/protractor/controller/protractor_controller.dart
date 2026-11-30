import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/services/feedback_service.dart';
import '../../../core/services/history_service.dart';
import '../../../core/utils/math_utils.dart';

enum ProtractorMode { half, full }

class ProtractorController extends GetxController {
  final _history = Get.find<HistoryService>();
  final _feedback = Get.find<FeedbackService>();

  final mode = ProtractorMode.half.obs;

  /// Arm directions in degrees, mathematical convention (0 = right, CCW+).
  final armA = 0.0.obs;
  final armB = 60.0.obs;
  final locked = false.obs;
  final snap = false.obs;
  int? _active;
  int _lastWhole = 60;

  double get angle {
    final d = (armB.value - armA.value).abs() % 360;
    if (mode.value == ProtractorMode.half) return d;
    return d;
  }

  double get displayAngle => mode.value == ProtractorMode.half
      ? angle
      : (angle > 180 ? 360 - angle : angle);
  double get reflex => 360 - displayAngle;

  Offset center(Size s) => mode.value == ProtractorMode.half
      ? Offset(s.width / 2, s.height - 24)
      : Offset(s.width / 2, s.height / 2);

  double radius(Size s) => mode.value == ProtractorMode.half
      ? math.min(s.width / 2 - 12, s.height - 48)
      : math.min(s.width, s.height) / 2 - 16;

  void setMode(ProtractorMode m) {
    mode.value = m;
    if (m == ProtractorMode.half) {
      armA.value = armA.value.clamp(0, 180);
      armB.value = armB.value.clamp(0, 180);
    }
  }

  double _touchAngle(Offset p, Size s) {
    final c = center(s);
    var a = MathUtils.radToDeg(math.atan2(c.dy - p.dy, p.dx - c.dx));
    if (mode.value == ProtractorMode.half) {
      if (a < -90) a = 180; // below-left of centre → snap to 180
      if (a < 0) a = 0;
      return a.clamp(0, 180);
    }
    return MathUtils.norm360(a);
  }

  void onPanStart(Offset p, Size s) {
    if (locked.value) return;
    final a = _touchAngle(p, s);
    final dA = MathUtils.angleDiff(armA.value, a).abs();
    final dB = MathUtils.angleDiff(armB.value, a).abs();
    _active = dA <= dB ? 0 : 1;
    _set(a);
  }

  void onPanUpdate(Offset p, Size s) {
    if (locked.value || _active == null) return;
    _set(_touchAngle(p, s));
  }

  void onPanEnd() => _active = null;

  void _set(double a) {
    if (snap.value) a = a.roundToDouble();
    if (_active == 0) {
      armA.value = a;
    } else {
      armB.value = a;
    }
    final whole = displayAngle.round();
    if (whole != _lastWhole) {
      _lastWhole = whole;
      if (whole % 5 == 0) _feedback.selection();
    }
  }

  void toggleLock() {
    locked.toggle();
    _feedback.medium();
  }

  void reset() {
    armA.value = 0;
    armB.value = mode.value == ProtractorMode.half ? 90 : 90;
  }

  void save() => _history.add(
    toolId: 'protractor',
    toolName: 'Protractor',
    value: '${displayAngle.toStringAsFixed(1)}°',
    details: 'Reflex ${reflex.toStringAsFixed(1)}°',
  );
}
