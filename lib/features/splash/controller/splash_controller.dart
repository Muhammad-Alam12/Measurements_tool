import 'dart:async';

import 'package:get/get.dart';

import '../../../app/routes/app_routes.dart';
import '../../../core/ads/ads_service.dart';
import '../../../core/services/storage_service.dart';

/// Shows the animated splash for [duration], then opens onboarding on the
/// first launch and the dashboard after that.
class SplashController extends GetxController {
  SplashController({this.duration = const Duration(milliseconds: 1800)});

  final Duration duration;
  Timer? _timer;
  bool _left = false;

  bool get onboarded =>
      Get.find<StorageService>().read<bool>(StorageKeys.onboardingDone) ??
      false;

  /// Where the splash goes next.
  String get nextRoute => onboarded ? Routes.home : Routes.onboarding;

  @override
  void onReady() {
    super.onReady();
    _timer = Timer(duration, leave);
  }

  void leave() {
    if (_left) return;
    _left = true;
    _timer?.cancel();
    final first = !onboarded;
    Get.offAllNamed(nextRoute);
    // The app-open ad never covers the splash or the first-run onboarding.
    AdsService.maybe?.onSplashFinished(firstLaunch: first);
  }

  @override
  void onClose() {
    _timer?.cancel();
    super.onClose();
  }
}
