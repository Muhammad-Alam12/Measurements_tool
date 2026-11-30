import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:permission_handler/permission_handler.dart';

import '../../../app/routes/app_routes.dart';
import '../../../core/services/permission_service.dart';
import '../../../core/services/storage_service.dart';

class OnboardingPage {
  const OnboardingPage(this.icon, this.title, this.body);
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
      Icons.straighten_rounded,
      'Your pocket toolbox',
      'Ruler, protractor, bubble level, compass, lux and sound meters, and more. All in one app, working offline.',
    ),
    OnboardingPage(
      Icons.sensors_rounded,
      'Real sensor readings',
      'MeasureKit reads your phone\'s accelerometer, magnetometer, light sensor, microphone and GPS, filtered for steady results.',
    ),
    OnboardingPage(
      Icons.bookmark_added_rounded,
      'Save & share',
      'Tap the bookmark on any tool to save a reading to History, then copy or share it.',
    ),
  ];

  /// Index of the final (permissions) page.
  int get permissionsPage => pages.length;

  final camera = PermState.checking.obs;
  final microphone = PermState.checking.obs;
  final location = PermState.checking.obs;

  @override
  void onReady() {
    super.onReady();
    refreshStatuses();
  }

  Future<void> refreshStatuses() async {
    camera.value = await _perm.status(Permission.camera);
    microphone.value = await _perm.status(Permission.microphone);
    location.value = await _perm.status(Permission.locationWhenInUse);
  }

  Future<void> requestCamera() async =>
      camera.value = await _perm.request(Permission.camera);
  Future<void> requestMicrophone() async =>
      microphone.value = await _perm.request(Permission.microphone);
  Future<void> requestLocation() async =>
      location.value = await _perm.request(Permission.locationWhenInUse);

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
