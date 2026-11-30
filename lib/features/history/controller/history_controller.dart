import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/models/history_entry.dart';
import '../../../core/services/history_service.dart';

class HistoryController extends GetxController {
  final service = Get.find<HistoryService>();
  final filterTool = RxnString();

  List<HistoryEntry> get visible => filterTool.value == null
      ? service.entries
      : service.entries.where((e) => e.toolId == filterTool.value).toList();

  /// Tool ids that appear in history, with their display names.
  Map<String, String> get toolsInHistory {
    final m = <String, String>{};
    for (final e in service.entries) {
      m[e.toolId] = e.toolName;
    }
    return m;
  }

  void setFilter(String? id) => filterTool.value = id;

  void copy(HistoryEntry e) => service.copy(e);
  void share(HistoryEntry e) => service.share(e);
  void shareAll() => service.shareAll();

  void delete(HistoryEntry e) {
    service.remove(e.id);
    Get.closeCurrentSnackbar();
    Get.snackbar(
      'Deleted',
      e.value,
      snackPosition: SnackPosition.BOTTOM,
      margin: const EdgeInsets.all(12),
      duration: const Duration(seconds: 1),
    );
  }

  Future<void> clearAll() async {
    final ok = await Get.dialog<bool>(
      AlertDialog(
        title: const Text('Clear history?'),
        content: const Text('All saved measurements will be deleted.'),
        actions: [
          TextButton(
            onPressed: () => Get.back(result: false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Get.back(result: true),
            child: const Text('Clear'),
          ),
        ],
      ),
    );
    if (ok == true) {
      await service.clear();
      filterTool.value = null;
    }
  }
}
