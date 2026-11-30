import 'package:get/get.dart';

import '../../../core/services/display_service.dart';
import '../../../core/services/feedback_service.dart';

/// ISO/IEC 7810 ID-1 card (credit/debit/ID card) dimensions.
class CardSpec {
  static const widthMm = 85.60;
  static const heightMm = 53.98;
}

class RulerCalibrationController extends GetxController {
  final display = Get.find<DisplayService>();
  final _feedback = Get.find<FeedbackService>();

  late final pxPerMm = display.pxPerMm.value.obs;

  double get minValue => display.hardwarePxPerMm * 0.6;
  double get maxValue => display.hardwarePxPerMm * 1.4;

  void set(double v) => pxPerMm.value = v.clamp(minValue, maxValue);

  void nudge(double delta) {
    _feedback.selection();
    set(pxPerMm.value + delta);
  }

  Future<void> save() async {
    await display.saveCalibration(pxPerMm.value);
    _feedback.medium();
    Get.back();
    Get.snackbar(
      'Ruler calibrated',
      '${pxPerMm.value.toStringAsFixed(3)} logical px per mm',
      snackPosition: SnackPosition.BOTTOM,
    );
  }

  void resetToHardware() => pxPerMm.value = display.hardwarePxPerMm;
}
