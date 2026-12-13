import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/utils/formatters.dart';
import '../../../core/widgets/tool_scaffold.dart';
import '../controller/unit_converter_controller.dart';
import '../controller/unit_definitions.dart';
import '../widgets/unit_dropdown.dart';

class UnitConverterView extends GetView<UnitConverterController> {
  const UnitConverterView({super.key});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return ToolScaffold(
      title: 'Unit Converter',
      onSave: controller.save,
      body: Column(
        children: [
          SizedBox(
            height: 56,
            child: Obx(() {
              // Read the observable here: values read only inside the lazy
              // itemBuilder are invisible to Obx and throw at runtime.
              final selected = controller.categoryIndex.value;
              return ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                itemCount: UnitData.categories.length,
                separatorBuilder: (_, _) => const SizedBox(width: 8),
                itemBuilder: (_, i) {
                  final c = UnitData.categories[i];
                  return ChoiceChip(
                    avatar: Icon(c.icon, size: 18),
                    label: Text(c.name),
                    selected: selected == i,
                    onSelected: (_) => controller.selectCategory(i),
                  );
                },
              );
            }),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(16),
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              children: [
                Card(
                  elevation: 0,
                  color: scheme.surfaceContainerHighest.withValues(alpha: 0.6),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Obx(() {
                      final cat = controller.category;
                      return Column(
                        children: [
                          TextField(
                            controller: controller.inputController,
                            onChanged: controller.onInput,
                            keyboardType: const TextInputType.numberWithOptions(
                              decimal: true,
                              signed: true,
                            ),
                            style: Theme.of(context).textTheme.headlineMedium
                                ?.copyWith(fontWeight: FontWeight.w700),
                            decoration: InputDecoration(
                              labelText: 'Value',
                              suffixText: controller.from.symbol,
                              fillColor: scheme.surface,
                            ),
                          ),
                          const SizedBox(height: 12),
                          UnitDropdown(
                            label: 'From',
                            units: cat.units,
                            value: controller.fromIndex.value,
                            onChanged: controller.setFrom,
                          ),
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 4),
                            child: IconButton.filledTonal(
                              tooltip: 'Swap',
                              onPressed: controller.swap,
                              icon: const Icon(Icons.swap_vert_rounded),
                            ),
                          ),
                          UnitDropdown(
                            label: 'To',
                            units: cat.units,
                            value: controller.toIndex.value,
                            onChanged: controller.setTo,
                          ),
                          const SizedBox(height: 16),
                          InkWell(
                            borderRadius: BorderRadius.circular(16),
                            onTap: controller.copyResult,
                            child: Container(
                              width: double.infinity,
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                color: scheme.primaryContainer,
                                borderRadius: BorderRadius.circular(16),
                              ),
                              child: Column(
                                children: [
                                  FittedBox(
                                    child: Text(
                                      '${controller.resultText} ${controller.to.symbol}',
                                      style: Theme.of(context)
                                          .textTheme
                                          .headlineMedium
                                          ?.copyWith(
                                            fontWeight: FontWeight.w800,
                                            color: scheme.onPrimaryContainer,
                                          ),
                                    ),
                                  ),
                                  Text(
                                    'Tap to copy',
                                    style: TextStyle(
                                      fontSize: 11,
                                      color: scheme.onPrimaryContainer,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      );
                    }),
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  'All units',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 4),
                Obx(() {
                  final cat = controller.category;
                  final from = controller.from;
                  final v = controller.input.value;
                  return Column(
                    children: [
                      for (final u in cat.units)
                        ListTile(
                          dense: true,
                          title: Text(u.name),
                          trailing: Text(
                            '${Fmt.smart(controller.convert(from, u, v))} ${u.symbol}',
                            style: const TextStyle(fontWeight: FontWeight.w700),
                          ),
                        ),
                    ],
                  );
                }),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
