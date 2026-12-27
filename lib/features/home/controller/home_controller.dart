import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/ads/ads_service.dart';

import '../../../core/constants/tools.dart';
import '../../../core/models/tool_item.dart';
import '../../../core/services/favorites_service.dart';
import '../../../core/services/feedback_service.dart';

class HomeController extends GetxController {
  final favorites = Get.find<FavoritesService>();
  final _feedback = Get.find<FeedbackService>();

  final tab = 0.obs;
  final query = ''.obs;
  final searchController = TextEditingController();

  List<ToolItem> get filtered =>
      Tools.all.where((t) => t.matches(query.value)).toList();

  List<ToolItem> get favoriteTools => Tools.all
      .where((t) => favorites.ids.contains(t.id) && t.matches(query.value))
      .toList();

  Map<ToolCategory, List<ToolItem>> get grouped {
    final map = <ToolCategory, List<ToolItem>>{};
    for (final t in filtered) {
      map.putIfAbsent(t.category, () => []).add(t);
    }
    return map;
  }

  void onSearch(String v) => query.value = v;

  void clearSearch() {
    searchController.clear();
    query.value = '';
  }

  void toggleFavorite(ToolItem t) {
    _feedback.selection();
    favorites.toggle(t.id);
  }

  /// Every tool tap on Home shows a full-screen ad first (when Firebase
  /// has `home_tap` and that tool on), then opens the tool.
  void open(ToolItem t) {
    _feedback.light();
    final ads = AdsService.maybe;
    if (ads == null) {
      Get.toNamed(t.route);
      return;
    }
    ads.showInterstitial(
      AdsService.placementHomeTap,
      toolId: t.id,
      then: () => Get.toNamed(t.route),
    );
  }

  @override
  void onClose() {
    searchController.dispose();
    super.onClose();
  }
}
