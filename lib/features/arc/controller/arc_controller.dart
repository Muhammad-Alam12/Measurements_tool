import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/services/feedback_service.dart';
import '../../../core/services/history_service.dart';
import '../../../core/services/settings_service.dart';

/// Which two values the user knows.
enum ArcMode { radiusAngle, chordHeight, radiusLength, chordRadius }

extension ArcModeX on ArcMode {
  String get label => switch (this) {
    ArcMode.radiusAngle => 'Radius + Angle',
    ArcMode.chordHeight => 'Chord + Height',
    ArcMode.radiusLength => 'Radius + Arc length',
    ArcMode.chordRadius => 'Chord + Radius',
  };

  String get firstLabel => switch (this) {
    ArcMode.radiusAngle || ArcMode.radiusLength => 'Radius (r)',
    ArcMode.chordHeight || ArcMode.chordRadius => 'Chord (c)',
  };

  String get secondLabel => switch (this) {
    ArcMode.radiusAngle => 'Central angle (θ)',
    ArcMode.chordHeight => 'Height / rise (h)',
    ArcMode.radiusLength => 'Arc length (L)',
    ArcMode.chordRadius => 'Radius (r)',
  };

  bool get secondIsAngle => this == ArcMode.radiusAngle;
}

/// Solved arc: everything derived from radius and central angle.
class ArcResult {
  ArcResult(this.radius, this.theta);

  final double radius;

  /// Central angle in radians, 0 < θ ≤ 2π.
  final double theta;

  double get degrees => theta * 180 / math.pi;
  double get arcLength => radius * theta;
  double get chord => 2 * radius * math.sin(theta / 2);
  double get height => radius * (1 - math.cos(theta / 2));
  double get diameter => 2 * radius;
  double get sectorArea => radius * radius * theta / 2;
  double get segmentArea => radius * radius * (theta - math.sin(theta)) / 2;
  double get circumference => 2 * math.pi * radius;
}

/// Pure arc maths, independent of UI so it can be unit tested.
class ArcSolver {
  ArcSolver._();

  /// Solves an arc from the two known values for [mode]. Throws
  /// [ArgumentError] with a user-facing message when the input is impossible.
  static ArcResult solve(ArcMode mode, double a, double b) {
    if (!a.isFinite || !b.isFinite || a <= 0 || b <= 0) {
      throw ArgumentError('Values must be greater than zero.');
    }
    return switch (mode) {
      ArcMode.radiusAngle => _fromRadiusAngle(a, b),
      ArcMode.chordHeight => _fromChordHeight(a, b),
      ArcMode.radiusLength => _fromRadiusLength(a, b),
      ArcMode.chordRadius => _fromChordRadius(a, b),
    };
  }

  static ArcResult _fromRadiusAngle(double r, double deg) {
    if (deg > 360) throw ArgumentError('Angle must be 360° or less.');
    return ArcResult(r, deg * math.pi / 180);
  }

  static ArcResult _fromChordHeight(double c, double h) {
    // r = (c²/4 + h²) / 2h ; works for minor (h<r) and major (h>r) arcs.
    final r = (c * c / 4 + h * h) / (2 * h);
    final theta = 2 * math.atan2(c / 2, r - h);
    return ArcResult(r, theta);
  }

  static ArcResult _fromRadiusLength(double r, double l) {
    final theta = l / r;
    if (theta > 2 * math.pi + 1e-9) {
      throw ArgumentError('Arc length can\'t exceed the circumference (2πr).');
    }
    return ArcResult(r, math.min(theta, 2 * math.pi));
  }

  static ArcResult _fromChordRadius(double c, double r) {
    if (c > 2 * r + 1e-9) {
      throw ArgumentError('Chord can\'t be longer than the diameter (2r).');
    }
    return ArcResult(r, 2 * math.asin(math.min(1, c / (2 * r))));
  }
}

class ArcController extends GetxController {
  final _history = Get.find<HistoryService>();
  final _feedback = Get.find<FeedbackService>();
  final _settings = Get.find<SettingsService>();

  static const units = ['mm', 'cm', 'm', 'in', 'ft'];

  final mode = ArcMode.radiusAngle.obs;
  final unit = 'cm'.obs;
  final result = Rxn<ArcResult>();
  final error = RxnString();

  final firstCtrl = TextEditingController();
  final secondCtrl = TextEditingController();

  @override
  void onInit() {
    super.onInit();
    unit.value = _settings.metric.value ? 'cm' : 'in';
    firstCtrl.addListener(solve);
    secondCtrl.addListener(solve);
  }

  @override
  void onClose() {
    firstCtrl.dispose();
    secondCtrl.dispose();
    super.onClose();
  }

  void setMode(ArcMode m) {
    if (m == mode.value) return;
    mode.value = m;
    firstCtrl.clear();
    secondCtrl.clear();
    _feedback.light();
    solve();
  }

  void setUnit(String u) => unit.value = u;

  double? _parse(String s) => double.tryParse(s.trim().replaceAll(',', '.'));

  void solve() {
    final a = _parse(firstCtrl.text);
    final b = _parse(secondCtrl.text);
    if (a == null || b == null) {
      result.value = null;
      error.value = null;
      return;
    }
    try {
      result.value = ArcSolver.solve(mode.value, a, b);
      error.value = null;
    } on ArgumentError catch (e) {
      result.value = null;
      error.value = e.message as String;
    }
  }

  String fmt(double v) {
    final a = v.abs();
    if (a >= 1000) return v.toStringAsFixed(1);
    if (a >= 100) return v.toStringAsFixed(2);
    return v.toStringAsFixed(3);
  }

  Future<void> save() async {
    final r = result.value;
    if (r == null) {
      Get.snackbar(
        'Nothing to save',
        'Enter two values first.',
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }
    final u = unit.value;
    await _history.add(
      toolId: 'arc',
      toolName: 'Arc Measure',
      value: 'L = ${fmt(r.arcLength)} $u',
      details:
          'r ${fmt(r.radius)} $u · θ ${r.degrees.toStringAsFixed(2)}° · '
          'chord ${fmt(r.chord)} $u · h ${fmt(r.height)} $u',
    );
    _feedback.medium();
  }
}
