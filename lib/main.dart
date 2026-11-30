import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import 'app/bindings/initial_binding.dart';
import 'app/routes/app_pages.dart';
import 'app/routes/app_routes.dart';
import 'app/theme/app_theme.dart';
import 'core/ads/ads_service.dart';
import 'core/ads/banner_ad_box.dart';
import 'core/services/settings_service.dart';
import 'core/services/storage_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Sensor maths assumes a portrait reference frame.
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  await InitialBinding.init();
  runApp(const MeasureKitApp());
  // Ads start only after the first screen is up.
  WidgetsBinding.instance.addPostFrameCallback(
    (_) => AdsService.maybe?.start(),
  );
}

class MeasureKitApp extends StatelessWidget {
  const MeasureKitApp({super.key});

  @override
  Widget build(BuildContext context) {
    final settings = Get.find<SettingsService>();
    final onboarded =
        Get.find<StorageService>().read<bool>(StorageKeys.onboardingDone) ??
        false;
    return GetMaterialApp(
      title: 'MeasureKit',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: settings.themeMode.value,
      initialRoute: onboarded ? Routes.home : Routes.onboarding,
      getPages: AppPages.pages,
      defaultTransition: Transition.fadeIn,
      builder: (context, child) => BannerAdShell(child: child),
      routingCallback: (routing) {
        // Opening any screen other than home counts as an action.
        final r = routing;
        if (r == null || r.isBack == true || r.isBottomSheet == true) return;
        if (r.isDialog == true) return;
        if (r.current == Routes.home || r.current == Routes.onboarding) return;
        AdsService.maybe?.onAction();
      },
    );
  }
}
