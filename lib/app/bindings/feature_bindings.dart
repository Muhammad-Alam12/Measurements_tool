import 'package:get/get.dart';

import '../../features/arc/controller/arc_controller.dart';
import '../../features/camera_measure/controller/camera_measure_controller.dart';
import '../../features/angle_camera/controller/angle_camera_controller.dart';
import '../../features/compass/controller/compass_controller.dart';
import '../../features/height_distance/controller/height_distance_controller.dart';
import '../../features/history/controller/history_controller.dart';
import '../../features/home/controller/home_controller.dart';
import '../../features/inclinometer/controller/inclinometer_controller.dart';
import '../../features/level/controller/level_controller.dart';
import '../../features/lux/controller/lux_controller.dart';
import '../../features/magnetometer/controller/magnetometer_controller.dart';
import '../../features/onboarding/controller/onboarding_controller.dart';
import '../../features/plumb_bob/controller/plumb_bob_controller.dart';
import '../../features/protractor/controller/protractor_controller.dart';
import '../../features/ruler/controller/ruler_calibration_controller.dart';
import '../../features/ruler/controller/ruler_controller.dart';
import '../../features/settings/controller/settings_controller.dart';
import '../../features/slope/controller/slope_controller.dart';
import '../../features/sound_meter/controller/sound_meter_controller.dart';
import '../../features/speedometer/controller/speedometer_controller.dart';
import '../../features/unit_converter/controller/unit_converter_controller.dart';
import '../../features/vibration/controller/vibration_controller.dart';

class OnboardingBinding extends Bindings {
  @override
  void dependencies() => Get.lazyPut(() => OnboardingController());
}

class HomeBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => HomeController());
    Get.lazyPut(() => HistoryController());
    Get.lazyPut(() => SettingsController());
  }
}

class SettingsBinding extends Bindings {
  @override
  void dependencies() => Get.lazyPut(() => SettingsController());
}

class HistoryBinding extends Bindings {
  @override
  void dependencies() => Get.lazyPut(() => HistoryController());
}

class RulerBinding extends Bindings {
  @override
  void dependencies() => Get.lazyPut(() => RulerController());
}

class RulerCalibrationBinding extends Bindings {
  @override
  void dependencies() => Get.lazyPut(() => RulerCalibrationController());
}

class AngleCameraBinding extends Bindings {
  @override
  void dependencies() => Get.lazyPut(() => AngleCameraController());
}

class ProtractorBinding extends Bindings {
  @override
  void dependencies() => Get.lazyPut(() => ProtractorController());
}

class InclinometerBinding extends Bindings {
  @override
  void dependencies() => Get.lazyPut(() => InclinometerController());
}

class SlopeBinding extends Bindings {
  @override
  void dependencies() => Get.lazyPut(() => SlopeController());
}

class LevelBinding extends Bindings {
  @override
  void dependencies() => Get.lazyPut(() => LevelController());
}

class CompassBinding extends Bindings {
  @override
  void dependencies() => Get.lazyPut(() => CompassController());
}

class LuxBinding extends Bindings {
  @override
  void dependencies() => Get.lazyPut(() => LuxController());
}

class SoundMeterBinding extends Bindings {
  @override
  void dependencies() => Get.lazyPut(() => SoundMeterController());
}

class MagnetometerBinding extends Bindings {
  @override
  void dependencies() => Get.lazyPut(() => MagnetometerController());
}

class VibrationBinding extends Bindings {
  @override
  void dependencies() => Get.lazyPut(() => VibrationController());
}

class PlumbBobBinding extends Bindings {
  @override
  void dependencies() => Get.lazyPut(() => PlumbBobController());
}

class HeightDistanceBinding extends Bindings {
  @override
  void dependencies() => Get.lazyPut(() => HeightDistanceController());
}

class SpeedometerBinding extends Bindings {
  @override
  void dependencies() => Get.lazyPut(() => SpeedometerController());
}

class UnitConverterBinding extends Bindings {
  @override
  void dependencies() => Get.lazyPut(() => UnitConverterController());
}

class ArcBinding extends Bindings {
  @override
  void dependencies() => Get.lazyPut(() => ArcController());
}

class CameraMeasureBinding extends Bindings {
  @override
  void dependencies() => Get.lazyPut(() => CameraMeasureController());
}
