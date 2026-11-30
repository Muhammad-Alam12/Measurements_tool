import 'package:get/get.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

import '../services/settings_service.dart';

/// Keeps the screen on while a measuring tool is open (if enabled in settings).
mixin KeepAwakeMixin on GetxController {
  @override
  void onInit() {
    super.onInit();
    if (Get.find<SettingsService>().keepAwake.value) {
      WakelockPlus.enable().catchError((_) {});
    }
  }

  @override
  void onClose() {
    WakelockPlus.disable().catchError((_) {});
    super.onClose();
  }
}
