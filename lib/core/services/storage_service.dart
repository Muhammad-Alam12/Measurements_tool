import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

/// Thin wrapper around GetStorage so the rest of the app never touches keys
/// directly.
class StorageService extends GetxService {
  static const _box = 'measurekit';

  late final GetStorage box;

  Future<StorageService> init() async {
    await GetStorage.init(_box);
    box = GetStorage(_box);
    return this;
  }

  T? read<T>(String key) => box.read<T>(key);

  /// JSON may round-trip whole doubles as ints, so read numbers defensively.
  double? readDouble(String key) => (box.read(key) as num?)?.toDouble();
  Future<void> write(String key, dynamic value) => box.write(key, value);
  Future<void> remove(String key) => box.remove(key);
}

class StorageKeys {
  StorageKeys._();

  static const onboardingDone = 'onboarding_done';
  static const themeMode = 'theme_mode';
  static const metric = 'units_metric';
  static const sound = 'sound_enabled';
  static const haptics = 'haptics_enabled';
  static const keepAwake = 'keep_awake';
  static const favorites = 'favorites';
  static const history = 'history';

  static const rulerPxPerMm = 'ruler_px_per_mm';
  static const levelOffsetRoll = 'level_offset_roll';
  static const levelOffsetPitch = 'level_offset_pitch';
  static const levelOffsetEdge = 'level_offset_edge';
  static const inclinoOffsetRoll = 'inclino_offset_roll';
  static const inclinoOffsetPitch = 'inclino_offset_pitch';
  static const slopeOffsetX = 'slope_offset_x';
  static const slopeOffsetY = 'slope_offset_y';
  static const compassTickStep = 'compass_tick_step';
  static const compassDeclination = 'compass_declination';
  static const soundMeterOffset = 'sound_meter_offset';
  static const magnetThreshold = 'magnet_threshold';
  static const eyeHeight = 'eye_height_m';
}
