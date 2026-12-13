import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:permission_handler/permission_handler.dart';

import '../../../app/routes/app_routes.dart';
import '../../../core/services/permission_service.dart';
import '../../../core/services/storage_service.dart';

/// What the illustration at the top of an onboarding page shows.
enum OnboardingArt { brand, tools, sensors, history }

class OnboardingPage {
  const OnboardingPage(this.art, this.icon, this.title, this.body);
  final OnboardingArt art;
  final IconData icon;
  final String title;
  final String body;
}

class OnboardingController extends GetxController {
  final _perm = Get.find<PermissionService>();
  final pageController = PageController();
  final page = 0.obs;

  final pages = const [
    OnboardingPage(
      OnboardingArt.brand,
      Icons.straighten_rounded,
      'Welcome to MeasureKit',
      'Your pocket toolbox. Measure length, angles, tilt, light, sound and more, all offline.',
    ),
    OnboardingPage(
      OnboardingArt.tools,
      Icons.grid_view_rounded,
      'Every tool in one place',
      'Ruler, camera measure, protractor, bubble level, compass, lux and sound meters, metal detector and a unit converter.',
    ),
    OnboardingPage(
      OnboardingArt.sensors,
      Icons.sensors_rounded,
      'Real sensor readings',
      "MeasureKit reads your phone's motion sensors, magnetometer, light sensor, camera and microphone, filtered for steady results. Calibrate any tool in a tap.",
    ),
    OnboardingPage(
      OnboardingArt.history,
      Icons.bookmark_added_rounded,
      'Save & share',
      'Tap the bookmark on any tool to save a reading to History, then copy or share it.',
    ),
  ];

  bool get isLastPage => page.value >= permissionsPage;

  void back() {
    if (page.value == 0) return;
    pageController.previousPage(
      duration: const Duration(milliseconds: 350),
      curve: Curves.easeOutCubic,
    );
  }

  /// Index of the final (permissions) page.
  int get permissionsPage => pages.length;

  final camera = PermState.checking.obs;
  final microphone = PermState.checking.obs;

  @override
  void onReady() {
    super.onReady();
    refreshStatuses();
  }

  Future<void> refreshStatuses() async {
    camera.value = await _perm.status(Permission.camera);
    microphone.value = await _perm.status(Permission.microphone);
  }

  Future<void> requestCamera() async =>
      camera.value = await _perm.request(Permission.camera);
  Future<void> requestMicrophone() async =>
      microphone.value = await _perm.request(Permission.microphone);

  void next() {
    if (page.value >= permissionsPage) {
      finish();
    } else {
      pageController.nextPage(
        duration: const Duration(milliseconds: 350),
        curve: Curves.easeOutCubic,
      );
    }
  }

  Future<void> finish() async {
    await Get.find<StorageService>().write(StorageKeys.onboardingDone, true);
    Get.offAllNamed(Routes.home);
  }

  @override
  void onClose() {
    pageController.dispose();
    super.onClose();
  }
}
