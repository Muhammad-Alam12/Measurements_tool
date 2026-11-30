import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controller/history_controller.dart';
import '../widgets/history_tile.dart';

class HistoryView extends GetView<HistoryController> {
  const HistoryView({super.key});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(
        title: const Text('History'),
        actions: [
          Obx(
            () => controller.service.entries.isEmpty
                ? const SizedBox.shrink()
                : Row(
                    children: [
                      IconButton(
                        tooltip: 'Share all',
                        icon: const Icon(Icons.ios_share_rounded),
                        onPressed: controller.shareAll,
                      ),
                      IconButton(
                        tooltip: 'Clear all',
                        icon: const Icon(Icons.delete_sweep_rounded),
                        onPressed: controller.clearAll,
                      ),
                    ],
                  ),
          ),
        ],
      ),
      body: Obx(() {
        final items = controller.visible;
        final tools = controller.toolsInHistory;
        if (controller.service.entries.isEmpty) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(32),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.bookmarks_outlined,
                    size: 64,
                    color: scheme.outlineVariant,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'No saved measurements yet',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Tap the bookmark icon inside any tool to save a reading.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: scheme.onSurfaceVariant),
                  ),
                ],
              ),
            ),
          );
        }
        return Column(
          children: [
            SizedBox(
              height: 52,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                children: [
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: const Text('All'),
                      selected: controller.filterTool.value == null,
                      onSelected: (_) => controller.setFilter(null),
                    ),
                  ),
                  for (final e in tools.entries)
                    Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ChoiceChip(
                        label: Text(e.value),
                        selected: controller.filterTool.value == e.key,
                        onSelected: (_) => controller.setFilter(e.key),
                      ),
                    ),
                ],
              ),
            ),
            Expanded(
              child: ListView.separated(
                itemCount: items.length,
                separatorBuilder: (_, _) =>
                    const Divider(height: 1, indent: 72),
                itemBuilder: (_, i) {
                  final e = items[i];
                  return HistoryTile(
                    entry: e,
                    onCopy: () => controller.copy(e),
                    onShare: () => controller.share(e),
                    onDelete: () => controller.delete(e),
                  );
                },
              ),
            ),
          ],
        );
      }),
    );
  }
}
