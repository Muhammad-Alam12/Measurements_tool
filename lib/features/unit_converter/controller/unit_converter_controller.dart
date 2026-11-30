import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import '../../../core/services/feedback_service.dart';
import '../../../core/services/history_service.dart';
import '../../../core/utils/formatters.dart';
import 'unit_definitions.dart';

class UnitConverterController extends GetxController {
  final _history = Get.find<HistoryService>();
  final _feedback = Get.find<FeedbackService>();

  final categoryIndex = 0.obs;
  final fromIndex = 2.obs;
  final toIndex = 5.obs;
  final input = 1.0.obs;
  final inputController = TextEditingController(text: '1');

  UnitCategory get category => UnitData.categories[categoryIndex.value];
  UnitDef get from => category.units[fromIndex.value];
  UnitDef get to => category.units[toIndex.value];

  double convert(UnitDef f, UnitDef t, double v) => t.fromBase(f.toBase(v));
  double get result => convert(from, to, input.value);
  String get resultText => Fmt.smart(result);

  void selectCategory(int i) {
    categoryIndex.value = i;
    fromIndex.value = 0;
    toIndex.value = category.units.length > 1 ? 1 : 0;
    _feedback.selection();
  }

  void setFrom(int i) => fromIndex.value = i;
  void setTo(int i) => toIndex.value = i;

  void onInput(String s) {
    final v = double.tryParse(s.replaceAll(',', '.'));
    input.value = v ?? 0;
  }

  void swap() {
    final f = fromIndex.value;
    fromIndex.value = toIndex.value;
    toIndex.value = f;
    _feedback.selection();
  }

  Future<void> copyResult() async {
    await Clipboard.setData(ClipboardData(text: '$resultText ${to.symbol}'));
    Get.snackbar(
      'Copied',
      '$resultText ${to.symbol}',
      snackPosition: SnackPosition.BOTTOM,
      duration: const Duration(seconds: 1),
    );
  }

  void save() => _history.add(
    toolId: 'unit_converter',
    toolName: 'Unit Converter',
    value:
        '${Fmt.smart(input.value)} ${from.symbol} = $resultText ${to.symbol}',
    details: category.name,
  );

  @override
  void onClose() {
    inputController.dispose();
    super.onClose();
  }
}
