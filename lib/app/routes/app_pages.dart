import 'package:get/get.dart';

import '../../features/angle_camera/view/angle_camera_view.dart';
import '../../features/arc/view/arc_view.dart';
import '../../features/camera_measure/view/camera_measure_view.dart';
import '../../features/compass/view/compass_view.dart';
import '../../features/height_distance/view/height_distance_view.dart';
import '../../features/history/view/history_view.dart';
import '../../features/home/view/home_view.dart';
import '../../features/inclinometer/view/inclinometer_view.dart';
import '../../features/level/view/level_view.dart';
import '../../features/lux/view/lux_view.dart';
import '../../features/magnetometer/view/magnetometer_view.dart';
import '../../features/onboarding/view/onboarding_view.dart';
import '../../features/plumb_bob/view/plumb_bob_view.dart';
import '../../features/protractor/view/protractor_view.dart';
import '../../features/ruler/view/ruler_calibration_view.dart';
import '../../features/ruler/view/ruler_view.dart';
import '../../features/settings/view/settings_view.dart';
import '../../features/slope/view/slope_view.dart';
import '../../features/sound_meter/view/sound_meter_view.dart';
import '../../features/speedometer/view/speedometer_view.dart';
import '../../features/unit_converter/view/unit_converter_view.dart';
import '../../features/vibration/view/vibration_view.dart';
import '../bindings/feature_bindings.dart';
import 'app_routes.dart';

class AppPages {
  AppPages._();

  static const _t = Transition.cupertino;

  static final pages = <GetPage<dynamic>>[
    GetPage(
      name: Routes.onboarding,
      page: () => const OnboardingView(),
      binding: OnboardingBinding(),
    ),
    GetPage(
      name: Routes.home,
      page: () => const HomeView(),
      binding: HomeBinding(),
    ),
    GetPage(
      name: Routes.settings,
      page: () => const SettingsView(),
      binding: SettingsBinding(),
      transition: _t,
    ),
    GetPage(
      name: Routes.history,
      page: () => const HistoryView(),
      binding: HistoryBinding(),
      transition: _t,
    ),
    GetPage(
      name: Routes.ruler,
      page: () => const RulerView(),
      binding: RulerBinding(),
      transition: _t,
    ),
    GetPage(
      name: Routes.rulerCalibration,
      page: () => const RulerCalibrationView(),
      binding: RulerCalibrationBinding(),
      transition: _t,
    ),
    GetPage(
      name: Routes.angleCamera,
      page: () => const AngleCameraView(),
      binding: AngleCameraBinding(),
      transition: _t,
    ),
    GetPage(
      name: Routes.protractor,
      page: () => const ProtractorView(),
      binding: ProtractorBinding(),
      transition: _t,
    ),
    GetPage(
      name: Routes.inclinometer,
      page: () => const InclinometerView(),
      binding: InclinometerBinding(),
      transition: _t,
    ),
    GetPage(
      name: Routes.slope,
      page: () => const SlopeView(),
      binding: SlopeBinding(),
      transition: _t,
    ),
    GetPage(
      name: Routes.level,
      page: () => const LevelView(),
      binding: LevelBinding(),
      transition: _t,
    ),
    GetPage(
      name: Routes.compass,
      page: () => const CompassView(),
      binding: CompassBinding(),
      transition: _t,
    ),
    GetPage(
      name: Routes.lux,
      page: () => const LuxView(),
      binding: LuxBinding(),
      transition: _t,
    ),
    GetPage(
      name: Routes.soundMeter,
      page: () => const SoundMeterView(),
      binding: SoundMeterBinding(),
      transition: _t,
    ),
    GetPage(
      name: Routes.magnetometer,
      page: () => const MagnetometerView(),
      binding: MagnetometerBinding(),
      transition: _t,
    ),
    GetPage(
      name: Routes.vibration,
      page: () => const VibrationView(),
      binding: VibrationBinding(),
      transition: _t,
    ),
    GetPage(
      name: Routes.plumbBob,
      page: () => const PlumbBobView(),
      binding: PlumbBobBinding(),
      transition: _t,
    ),
    GetPage(
      name: Routes.heightDistance,
      page: () => const HeightDistanceView(),
      binding: HeightDistanceBinding(),
      transition: _t,
    ),
    GetPage(
      name: Routes.speedometer,
      page: () => const SpeedometerView(),
      binding: SpeedometerBinding(),
      transition: _t,
    ),
    GetPage(
      name: Routes.unitConverter,
      page: () => const UnitConverterView(),
      binding: UnitConverterBinding(),
      transition: _t,
    ),
    GetPage(
      name: Routes.arc,
      page: () => const ArcView(),
      binding: ArcBinding(),
      transition: _t,
    ),
    GetPage(
      name: Routes.cameraMeasure,
      page: () => const CameraMeasureView(),
      binding: CameraMeasureBinding(),
      transition: _t,
    ),
  ];
}
