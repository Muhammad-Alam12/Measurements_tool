import 'package:flutter/services.dart';
import 'package:get/get.dart';

import 'storage_service.dart';

/// Converts physical millimetres to Flutter logical pixels.
///
/// On Android the real panel density (DisplayMetrics.ydpi / density) is read
/// through a small platform channel implemented in MainActivity.kt. A user
/// calibration (credit card) overrides the hardware estimate.
class DisplayService extends GetxService {
  DisplayService(this._storage);

  final StorageService _storage;
  static const _channel = MethodChannel('measurekit/display');

  /// Logical pixels per millimetre estimated from hardware.
  double hardwarePxPerMm = 160 / 25.4;
  final pxPerMm = (160 / 25.4).obs;
  final isCalibrated = false.obs;

  Future<DisplayService> init() async {
    try {
      final res = await _channel
          .invokeMapMethod<String, dynamic>('metrics')
          .timeout(const Duration(seconds: 3));
      final ydpi = (res?['ydpi'] as num?)?.toDouble();
      final density = (res?['density'] as num?)?.toDouble();
      if (ydpi != null && density != null && ydpi > 50 && density > 0) {
        hardwarePxPerMm = ydpi / density / 25.4;
      }
    } catch (_) {
      // keep default
    }
    final saved = _storage.readDouble(StorageKeys.rulerPxPerMm);
    isCalibrated.value = saved != null;
    pxPerMm.value = saved ?? hardwarePxPerMm;
    return this;
  }

  Future<void> saveCalibration(double value) async {
    pxPerMm.value = value;
    isCalibrated.value = true;
    await _storage.write(StorageKeys.rulerPxPerMm, value);
  }

  Future<void> resetCalibration() async {
    pxPerMm.value = hardwarePxPerMm;
    isCalibrated.value = false;
    await _storage.remove(StorageKeys.rulerPxPerMm);
  }
}
