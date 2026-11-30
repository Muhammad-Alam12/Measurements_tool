import 'dart:async';

import 'package:flutter_compass/flutter_compass.dart';
import 'package:get/get.dart';

import '../../../core/mixins/keep_awake_mixin.dart';
import '../../../core/services/feedback_service.dart';
import '../../../core/services/history_service.dart';
import '../../../core/services/settings_service.dart';
import '../../../core/services/storage_service.dart';
import '../../../core/utils/low_pass_filter.dart';
import '../../../core/utils/math_utils.dart';

class CompassController extends GetxController with KeepAwakeMixin {
  final _storage = Get.find<StorageService>();
  final _history = Get.find<HistoryService>();
  final _feedback = Get.find<FeedbackService>();
  final settings = Get.find<SettingsService>();

  StreamSubscription<CompassEvent>? _sub;
  final _filter = AngleLowPass(alpha: 0.25);

  final available = true.obs;
  final loading = true.obs;

  /// Magnetic heading 0..360 (smoothed).
  final heading = 0.0.obs;

  /// Platform accuracy estimate in degrees (null when unknown).
  final accuracy = RxnDouble();
  final soundOn = true.obs;
  final tickStep = 10.obs; // degrees between ticks
  final declination = 0.0.obs; // east positive
  final showTrue = false.obs;
  final locked = false.obs;

  double? _prev;

  double get displayHeading => showTrue.value
      ? MathUtils.norm360(heading.value + declination.value)
      : heading.value;

  static const _labels = ['N', 'NE', 'E', 'SE', 'S', 'SW', 'W', 'NW'];
  String get cardinal => _labels[((displayHeading + 22.5) % 360 ~/ 45)];

  bool get needsCalibration {
    final a = accuracy.value;
    return a != null && (a < 0 || a > 25);
  }

  @override
  void onInit() {
    super.onInit();
    tickStep.value = (_storage.read<int>(StorageKeys.compassTickStep)) ?? 10;
    declination.value =
        _storage.readDouble(StorageKeys.compassDeclination) ?? 0;
    showTrue.value = declination.value != 0;
    soundOn.value = settings.sound.value;
    _start();
  }

  void _start() {
    final events = FlutterCompass.events;
    if (events == null) {
      available.value = false;
      loading.value = false;
      return;
    }
    available.value = true;
    _sub?.cancel();
    Timer(const Duration(seconds: 4), () {
      if (loading.value) {
        loading.value = false;
        available.value = false;
      }
    });
    _sub = events.listen(
      (e) {
        final h = e.heading;
        if (h == null) {
          // Device lacks a magnetometer.
          available.value = false;
          loading.value = false;
          return;
        }
        loading.value = false;
        accuracy.value = e.accuracy;
        if (locked.value) return;
        final value = _filter.filter(MathUtils.norm360(h));
        heading.value = value;
        _maybeSound(value);
      },
      onError: (_) {
        available.value = false;
        loading.value = false;
      },
    );
  }

  /// Tick every [tickStep]° crossed; distinct tone when crossing N/E/S/W.
  void _maybeSound(double h) {
    final prev = _prev;
    _prev = h;
    if (prev == null || !soundOn.value) return;
    final diff = MathUtils.angleDiff(prev, h);
    if (diff.abs() < 0.05) return;
    // Unwrap so crossings over 0/360 are detected.
    final a = prev;
    final b = prev + diff;
    final lo = a < b ? a : b;
    final hi = a < b ? b : a;
    final crossedCardinal = (hi / 90).floor() != (lo / 90).floor();
    if (crossedCardinal) {
      _feedback.play(Sfx.cardinal, force: true);
      _feedback.medium();
      return;
    }
    final step = tickStep.value.toDouble();
    if ((hi / step).floor() != (lo / step).floor()) {
      _feedback.play(Sfx.tick, force: true);
      _feedback.selection();
    }
  }

  void toggleSound() => soundOn.toggle();

  void setTickStep(int v) {
    tickStep.value = v;
    _storage.write(StorageKeys.compassTickStep, v);
  }

  void setDeclination(double v) {
    declination.value = v;
    _storage.write(StorageKeys.compassDeclination, v);
  }

  void toggleLock() {
    locked.toggle();
    _feedback.medium();
  }

  void retry() {
    loading.value = true;
    _start();
  }

  void save() => _history.add(
    toolId: 'compass',
    toolName: 'Compass',
    value: '${displayHeading.toStringAsFixed(0)}° $cardinal',
    details: showTrue.value
        ? 'True heading (declination ${declination.value.toStringAsFixed(1)}°)'
        : 'Magnetic heading',
  );

  @override
  void onClose() {
    _sub?.cancel();
    super.onClose();
  }
}
