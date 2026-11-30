import 'dart:async';
import 'dart:math' as math;

import 'package:geolocator/geolocator.dart';
import 'package:get/get.dart';
import 'package:permission_handler/permission_handler.dart' show Permission;

import '../../../core/mixins/keep_awake_mixin.dart';
import '../../../core/services/history_service.dart';
import '../../../core/services/permission_service.dart';
import '../../../core/services/settings_service.dart';

enum SpeedUnit { kmh, mph, ms, knots }

extension SpeedUnitX on SpeedUnit {
  String get label => switch (this) {
    SpeedUnit.kmh => 'km/h',
    SpeedUnit.mph => 'mph',
    SpeedUnit.ms => 'm/s',
    SpeedUnit.knots => 'kn',
  };

  double fromMs(double v) => switch (this) {
    SpeedUnit.kmh => v * 3.6,
    SpeedUnit.mph => v * 2.236936,
    SpeedUnit.ms => v,
    SpeedUnit.knots => v * 1.943844,
  };

  /// Sensible full-scale value for the gauge.
  double get gaugeMax => switch (this) {
    SpeedUnit.kmh => 200,
    SpeedUnit.mph => 120,
    SpeedUnit.ms => 60,
    SpeedUnit.knots => 100,
  };
}

class SpeedometerController extends GetxController with KeepAwakeMixin {
  final _perm = Get.find<PermissionService>();
  final _history = Get.find<HistoryService>();
  final settings = Get.find<SettingsService>();

  final permission = PermState.checking.obs;
  final serviceEnabled = true.obs;
  final waitingForFix = true.obs;
  final error = RxnString();

  final unit = SpeedUnit.kmh.obs;
  final speedMs = 0.0.obs;
  final maxSpeedMs = 0.0.obs;
  final altitudeM = 0.0.obs;
  final altitudeAccuracy = 0.0.obs;
  final accuracyM = 0.0.obs;
  final distanceM = 0.0.obs;
  final heading = 0.0.obs;
  final elapsed = Duration.zero.obs;
  final running = true.obs;

  StreamSubscription<Position>? _sub;
  StreamSubscription<ServiceStatus>? _serviceSub;
  Position? _last;
  final _stopwatch = Stopwatch();
  Timer? _clock;

  bool get metric => settings.metric.value;
  double get speed => unit.value.fromMs(speedMs.value);
  double get maxSpeed => unit.value.fromMs(maxSpeedMs.value);
  double get avgSpeedMs => _stopwatch.elapsed.inSeconds == 0
      ? 0
      : distanceM.value / _stopwatch.elapsed.inSeconds;
  String get altitudeText => metric
      ? '${altitudeM.value.toStringAsFixed(0)} m'
      : '${(altitudeM.value * 3.28084).toStringAsFixed(0)} ft';
  String get distanceText => metric
      ? (distanceM.value < 1000
            ? '${distanceM.value.toStringAsFixed(0)} m'
            : '${(distanceM.value / 1000).toStringAsFixed(2)} km')
      : '${(distanceM.value / 1609.344).toStringAsFixed(2)} mi';

  @override
  void onInit() {
    super.onInit();
    unit.value = metric ? SpeedUnit.kmh : SpeedUnit.mph;
  }

  @override
  void onReady() {
    super.onReady();
    requestAndStart();
    _serviceSub = Geolocator.getServiceStatusStream().listen((s) {
      serviceEnabled.value = s == ServiceStatus.enabled;
      if (serviceEnabled.value && _sub == null) _startStream();
    }, onError: (_) {});
  }

  Future<void> requestAndStart() async {
    permission.value = await _perm.request(Permission.locationWhenInUse);
    if (permission.value != PermState.granted) return;
    serviceEnabled.value = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled.value) return;
    _startStream();
  }

  Future<void> openLocationSettings() => Geolocator.openLocationSettings();

  void _startStream() {
    _sub?.cancel();
    error.value = null;
    waitingForFix.value = true;
    _stopwatch.start();
    _clock ??= Timer.periodic(
      const Duration(seconds: 1),
      (_) => elapsed.value = _stopwatch.elapsed,
    );
    _sub =
        Geolocator.getPositionStream(
          locationSettings: const LocationSettings(
            accuracy: LocationAccuracy.bestForNavigation,
            distanceFilter: 0,
          ),
        ).listen(
          _onPosition,
          onError: (Object e) {
            error.value = e.toString();
            _sub = null;
          },
        );
  }

  void _onPosition(Position p) {
    waitingForFix.value = false;
    if (!running.value) return;
    final s = p.speed.isNaN || p.speed < 0 ? 0.0 : p.speed;
    // Ignore GPS jitter when standing still.
    speedMs.value = s < 0.3 ? 0 : s;
    maxSpeedMs.value = math.max(maxSpeedMs.value, speedMs.value);
    altitudeM.value = p.altitude;
    altitudeAccuracy.value = p.altitudeAccuracy;
    accuracyM.value = p.accuracy;
    if (p.heading >= 0) heading.value = p.heading;
    final last = _last;
    if (last != null && p.accuracy < 30) {
      final d = Geolocator.distanceBetween(
        last.latitude,
        last.longitude,
        p.latitude,
        p.longitude,
      );
      // Only accumulate real movement (beyond noise).
      if (d > math.max(2, p.accuracy * 0.5) && speedMs.value > 0) {
        distanceM.value += d;
      }
    }
    _last = p;
  }

  void setUnit(SpeedUnit u) => unit.value = u;

  void toggleRunning() {
    running.toggle();
    running.value ? _stopwatch.start() : _stopwatch.stop();
  }

  void resetTrip() {
    maxSpeedMs.value = 0;
    distanceM.value = 0;
    _last = null;
    _stopwatch
      ..reset()
      ..start();
    elapsed.value = Duration.zero;
  }

  String get elapsedText {
    final e = elapsed.value;
    String two(int n) => n.toString().padLeft(2, '0');
    return '${two(e.inHours)}:${two(e.inMinutes % 60)}:${two(e.inSeconds % 60)}';
  }

  void save() => _history.add(
    toolId: 'speedometer',
    toolName: 'Speed & Altitude',
    value: '${speed.toStringAsFixed(1)} ${unit.value.label}',
    details:
        'Max ${maxSpeed.toStringAsFixed(1)} ${unit.value.label} · Alt $altitudeText · Trip $distanceText',
  );

  @override
  void onClose() {
    _sub?.cancel();
    _serviceSub?.cancel();
    _clock?.cancel();
    super.onClose();
  }
}
