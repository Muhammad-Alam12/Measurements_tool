import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'storage_service.dart';

/// App-wide user preferences, reactive so every screen updates instantly.
class SettingsService extends GetxService {
  SettingsService(this._storage);

  final StorageService _storage;

  final themeMode = ThemeMode.system.obs;
  final metric = true.obs;
  final sound = true.obs;
  final haptics = true.obs;
  final keepAwake = true.obs;

  SettingsService init() {
    themeMode.value = ThemeMode.values.firstWhere(
      (m) => m.name == _storage.read<String>(StorageKeys.themeMode),
      orElse: () => ThemeMode.system,
    );
    metric.value = _storage.read<bool>(StorageKeys.metric) ?? true;
    sound.value = _storage.read<bool>(StorageKeys.sound) ?? true;
    haptics.value = _storage.read<bool>(StorageKeys.haptics) ?? true;
    keepAwake.value = _storage.read<bool>(StorageKeys.keepAwake) ?? true;
    return this;
  }

  void setThemeMode(ThemeMode mode) {
    themeMode.value = mode;
    _storage.write(StorageKeys.themeMode, mode.name);
    Get.changeThemeMode(mode);
  }

  void setMetric(bool v) {
    metric.value = v;
    _storage.write(StorageKeys.metric, v);
  }

  void setSound(bool v) {
    sound.value = v;
    _storage.write(StorageKeys.sound, v);
  }

  void setHaptics(bool v) {
    haptics.value = v;
    _storage.write(StorageKeys.haptics, v);
  }

  void setKeepAwake(bool v) {
    keepAwake.value = v;
    _storage.write(StorageKeys.keepAwake, v);
  }

  /// Clears every per-tool calibration value.
  Future<void> resetCalibrations() async {
    for (final k in [
      StorageKeys.rulerPxPerMm,
      StorageKeys.levelOffsetRoll,
      StorageKeys.levelOffsetPitch,
      StorageKeys.levelOffsetEdge,
      StorageKeys.inclinoOffsetRoll,
      StorageKeys.inclinoOffsetPitch,
      StorageKeys.slopeOffsetX,
      StorageKeys.slopeOffsetY,
      StorageKeys.soundMeterOffset,
    ]) {
      await _storage.remove(k);
    }
  }

  Future<void> resetRulerCalibration() =>
      _storage.remove(StorageKeys.rulerPxPerMm);
}
