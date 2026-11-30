import 'dart:async';

import 'package:get/get.dart';
import 'package:noise_meter/noise_meter.dart';
import 'package:permission_handler/permission_handler.dart';

import '../../../core/mixins/keep_awake_mixin.dart';
import '../../../core/services/history_service.dart';
import '../../../core/services/permission_service.dart';
import '../../../core/services/sensor_watchdog.dart';
import '../../../core/services/storage_service.dart';
import '../../../core/utils/low_pass_filter.dart';
import '../../../core/utils/running_stats.dart';

class SoundMeterController extends GetxController with KeepAwakeMixin {
  final _perm = Get.find<PermissionService>();
  final _storage = Get.find<StorageService>();
  final _history = Get.find<HistoryService>();

  final permission = PermState.checking.obs;
  final available = true.obs;
  final recording = false.obs;
  final db = 0.0.obs;
  final peak = 0.0.obs;
  final offset = 0.0.obs; // user calibration, dB
  final stats = RunningStats(window: 120);
  final tick = 0.obs;

  StreamSubscription<NoiseReading>? _sub;
  SensorWatchdog? _watchdog;
  final _smooth = LowPassFilter(alpha: 0.35);
  DateTime _lastUi = DateTime.fromMillisecondsSinceEpoch(0);

  @override
  void onInit() {
    super.onInit();
    offset.value = _storage.readDouble(StorageKeys.soundMeterOffset) ?? 0;
  }

  @override
  void onReady() {
    super.onReady();
    requestAndStart();
  }

  Future<void> requestAndStart() async {
    permission.value = await _perm.request(Permission.microphone);
    if (permission.value == PermState.granted) start();
  }

  void start() {
    stop();
    available.value = true;
    _watchdog = SensorWatchdog(
      onTimeout: () => available.value = false,
      timeout: const Duration(seconds: 4),
    )..start();
    try {
      _sub = NoiseMeter().noise.listen(
        _onReading,
        onError: (_) {
          available.value = false;
          recording.value = false;
        },
        cancelOnError: true,
      );
      recording.value = true;
    } catch (_) {
      available.value = false;
    }
  }

  void _onReading(NoiseReading r) {
    _watchdog?.ping();
    final raw = r.meanDecibel;
    if (raw.isNaN || raw.isInfinite) return;
    final v = (_smooth.filter(raw) + offset.value).clamp(0.0, 140.0);
    final pk = (r.maxDecibel + offset.value).clamp(0.0, 140.0);
    if (pk > peak.value) peak.value = pk;
    // Throttle UI/statistics to ~10 Hz.
    final now = DateTime.now();
    if (now.difference(_lastUi).inMilliseconds < 100) return;
    _lastUi = now;
    db.value = v;
    stats.add(v);
    tick.value++;
  }

  void stop() {
    _sub?.cancel();
    _sub = null;
    _watchdog?.dispose();
    recording.value = false;
  }

  void toggle() => recording.value ? stop() : start();

  void reset() {
    stats.reset();
    peak.value = 0;
    tick.value++;
  }

  void setOffset(double v) {
    offset.value = v;
    _storage.write(StorageKeys.soundMeterOffset, v);
  }

  String describe(double v) {
    if (v < 30) return 'Very quiet · whisper';
    if (v < 45) return 'Quiet · library';
    if (v < 60) return 'Moderate · conversation';
    if (v < 75) return 'Loud · busy traffic';
    if (v < 85) return 'Very loud · prolonged exposure risk';
    return 'Dangerous · hearing protection advised';
  }

  void save() => _history.add(
    toolId: 'sound_meter',
    toolName: 'Sound Meter',
    value: '${db.value.toStringAsFixed(1)} dB',
    details: stats.hasData
        ? 'Min ${stats.min.toStringAsFixed(0)} · Avg ${stats.avg.toStringAsFixed(0)} · Max ${stats.max.toStringAsFixed(0)} · Peak ${peak.value.toStringAsFixed(0)} dB'
        : null,
  );

  @override
  void onClose() {
    stop();
    super.onClose();
  }
}
