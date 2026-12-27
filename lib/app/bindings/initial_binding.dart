import 'package:get/get.dart';

import '../../core/ads/ads_service.dart';
import '../../core/remote/remote_config_service.dart';

import '../../core/services/display_service.dart';
import '../../core/services/favorites_service.dart';
import '../../core/services/feedback_service.dart';
import '../../core/services/history_service.dart';
import '../../core/services/permission_service.dart';
import '../../core/services/settings_service.dart';
import '../../core/services/storage_service.dart';

/// Registers the permanent app services. Called once from main() before
/// runApp so every screen can `Get.find` them synchronously.
class InitialBinding {
  InitialBinding._();

  static Future<void> init() async {
    final storage = await Get.putAsync(
      () => StorageService().init(),
      permanent: true,
    );
    final settings = Get.put(SettingsService(storage).init(), permanent: true);
    Get.put(PermissionService(), permanent: true);
    Get.put(HistoryService(storage).init(), permanent: true);
    Get.put(FavoritesService(storage).init(), permanent: true);
    await Get.putAsync(() => DisplayService(storage).init(), permanent: true);
    Get.put(FeedbackService(settings), permanent: true).init();
    // Firebase Remote Config first: it decides which ads show.
    await Get.putAsync(
      () => RemoteConfigService(storage).init(),
      permanent: true,
    );
    await Get.putAsync(() => AdsService(storage).init(), permanent: true);
  }
}
