import 'package:get/get.dart';

import '../../../core/mixins/keep_awake_mixin.dart';
import '../../../core/services/feedback_service.dart';
import '../../../core/services/history_service.dart';
import '../../../core/services/storage_service.dart';
import '../../../core/services/tilt_sensor.dart';
import '../../../core/utils/math_utils.dart';

enum LevelMode { surface, edge }

class LevelController extends GetxController with KeepAwakeMixin {
  static const tolerance = 0.5; // degrees

  final _storage = Get.find<StorageService>();
  final _history = Get.find<HistoryService>();
  final _feedback = Get.find<FeedbackService>();
  late final TiltSensor _sensor;

  final available = true.obs;
  final mode = LevelMode.surface.obs;

  /// Surface mode: roll (x) and pitch (y), degrees.
  final roll = 0.0.obs;
  final pitch = 0.0.obs;

  /// Edge mode: deviation of the resting edge from level, degrees.
  final edge = 0.0.obs;

  final isLevel = false.obs;
  final alertsOn = true.obs;

  double _offRoll = 0, _offPitch = 0, _offEdge = 0;
  double _rawRoll = 0, _rawPitch = 0, _rawEdge = 0;
  DateTime _lastAlert = DateTime.fromMillisecondsSinceEpoch(0);

  @override
  void onInit() {
    super.onInit();
    _offRoll = _storage.readDouble(StorageKeys.levelOffsetRoll) ?? 0;
    _offPitch = _storage.readDouble(StorageKeys.levelOffsetPitch) ?? 0;
    _offEdge = _storage.readDouble(StorageKeys.levelOffsetEdge) ?? 0;
    _sensor = TiltSensor(
      onData: _onData,
      onUnavailable: () => available.value = false,
      alpha: 0.1,
    )..start();
  }

  void _onData(double x, double y, double z) {
    _rawRoll = MathUtils.roll(x, y, z);
    _rawPitch = MathUtils.pitch(x, y, z);
    _rawEdge = MathUtils.edgeDeviation(x, y);
    roll.value = _rawRoll - _offRoll;
    pitch.value = _rawPitch - _offPitch;
    edge.value = _rawEdge - _offEdge;

    final level = mode.value == LevelMode.surface
        ? roll.value.abs() <= tolerance && pitch.value.abs() <= tolerance
        : edge.value.abs() <= tolerance;
    if (level && !isLevel.value) _onBecameLevel();
    isLevel.value = level;
  }

  void _onBecameLevel() {
    if (!alertsOn.value) return;
    final now = DateTime.now();
    if (now.difference(_lastAlert).inMilliseconds < 800) return; // debounce
    _lastAlert = now;
    _feedback.heavy();
    _feedback.play(Sfx.beep);
  }

  void setMode(LevelMode m) {
    mode.value = m;
    isLevel.value = false;
  }

  Future<void> calibrate() async {
    if (mode.value == LevelMode.surface) {
      _offRoll = _rawRoll;
      _offPitch = _rawPitch;
      await _storage.write(StorageKeys.levelOffsetRoll, _offRoll);
      await _storage.write(StorageKeys.levelOffsetPitch, _offPitch);
    } else {
      _offEdge = _rawEdge;
      await _storage.write(StorageKeys.levelOffsetEdge, _offEdge);
    }
    _feedback.medium();
    Get.snackbar(
      'Calibrated',
      'This position is now level (0.0°)',
      snackPosition: SnackPosition.BOTTOM,
    );
  }

  Future<void> resetCalibration() async {
    _offRoll = _offPitch = _offEdge = 0;
    await _storage.remove(StorageKeys.levelOffsetRoll);
    await _storage.remove(StorageKeys.levelOffsetPitch);
    await _storage.remove(StorageKeys.levelOffsetEdge);
  }

  void retry() {
    available.value = true;
    _sensor.start();
  }

  void save() => _history.add(
    toolId: 'level',
    toolName: 'Bubble Level',
    value: mode.value == LevelMode.surface
        ? 'X ${roll.value.toStringAsFixed(1)}° · Y ${pitch.value.toStringAsFixed(1)}°'
        : '${edge.value.toStringAsFixed(1)}°',
    details:
        '${mode.value == LevelMode.surface ? 'Surface' : 'Edge'} mode · ${isLevel.value ? 'level' : 'not level'}',
  );

  @override
  void onClose() {
    _sensor.stop();
    super.onClose();
  }
}
