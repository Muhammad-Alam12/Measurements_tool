import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/constants/app_info.dart';
import '../../../core/widgets/brand_mark.dart';

import '../../../core/models/tool_item.dart';
import '../controller/home_controller.dart';
import 'tool_card.dart';

class DashboardTab extends GetView<HomeController> {
  const DashboardTab({super.key});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Obx(() {
          final favs = controller.favoriteTools;
          final groups = controller.grouped;
          final searching = controller.query.value.isNotEmpty;
          return CustomScrollView(
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            slivers: [
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 4),
                  child: Row(
                    children: [
                      Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(13),
                          gradient: const LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [
                              BrandColors.tealLight,
                              BrandColors.tealDark,
                            ],
                          ),
                        ),
                        child: const Center(child: BrandMark(size: 34)),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              AppInfo.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: Theme.of(context).textTheme.headlineSmall
                                  ?.copyWith(fontWeight: FontWeight.w800),
                            ),
                            Text(
                              'All-in-one measurement tools',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: Theme.of(context).textTheme.bodySmall
                                  ?.copyWith(color: scheme.onSurfaceVariant),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                  child: TextField(
                    controller: controller.searchController,
                    onChanged: controller.onSearch,
                    textInputAction: TextInputAction.search,
                    decoration: InputDecoration(
                      hintText: 'Search tools (e.g. angle, dB, light)',
                      prefixIcon: const Icon(Icons.search_rounded),
                      suffixIcon: searching
                          ? IconButton(
                              icon: const Icon(Icons.close_rounded),
                              onPressed: controller.clearSearch,
                            )
                          : null,
                    ),
                  ),
                ),
              ),
              if (favs.isNotEmpty) ...[
                _header(context, 'Favorites', Icons.star_rounded),
                _grid(favs),
              ],
              if (groups.isEmpty)
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: Center(
                    child: Text(
                      'No tools match "${controller.query.value}"',
                      style: TextStyle(color: scheme.onSurfaceVariant),
                    ),
                  ),
                ),
              for (final entry in groups.entries) ...[
                _header(context, entry.key.label, null),
                _grid(entry.value),
              ],
              const SliverToBoxAdapter(child: SizedBox(height: 24)),
            ],
          );
        }),
      ),
    );
  }

  Widget _header(BuildContext context, String title, IconData? icon) {
    return SliverToBoxAdapter(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
        child: Row(
          children: [
            if (icon != null) ...[
              Icon(icon, size: 18, color: const Color(0xFFFFB300)),
              const SizedBox(width: 6),
            ],
            Text(
              title,
              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w700,
                letterSpacing: 0.4,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _grid(List<ToolItem> tools) {
    return SliverPadding(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      sliver: SliverGrid(
        gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
          maxCrossAxisExtent: 220,
          mainAxisExtent: 148,
          crossAxisSpacing: 4,
          mainAxisSpacing: 4,
        ),
        delegate: SliverChildBuilderDelegate((context, i) {
          final t = tools[i];
          return Obx(
            () => ToolCard(
              tool: t,
              isFavorite: controller.favorites.ids.contains(t.id),
              onTap: () => controller.open(t),
              onFavorite: () => controller.toggleFavorite(t),
            ),
          );
        }, childCount: tools.length),
      ),
    );
  }
}
