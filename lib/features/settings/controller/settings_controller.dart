import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../app/routes/app_routes.dart';
import '../../../core/services/display_service.dart';
import '../../../core/services/feedback_service.dart';
import '../../../core/services/history_service.dart';
import '../../../core/services/settings_service.dart';

class SettingsController extends GetxController {
  final settings = Get.find<SettingsService>();
  final display = Get.find<DisplayService>();
  final _history = Get.find<HistoryService>();
  final _feedback = Get.find<FeedbackService>();

  void setTheme(ThemeMode m) => settings.setThemeMode(m);
  void setMetric(bool v) => settings.setMetric(v);

  void setSound(bool v) {
    settings.setSound(v);
    if (v) _feedback.play(Sfx.beep);
  }

  void setHaptics(bool v) {
    settings.setHaptics(v);
    if (v) _feedback.medium();
  }

  void setKeepAwake(bool v) => settings.setKeepAwake(v);

  void calibrateRuler() => Get.toNamed(Routes.rulerCalibration);

  Future<void> resetRuler() async {
    await display.resetCalibration();
    _toast('Ruler calibration reset to hardware estimate');
  }

  Future<void> resetAllCalibrations() async {
    final ok = await _confirm(
      'Reset all calibrations?',
      'Ruler scale, level/inclinometer/slope zero points, and sound offset will be cleared.',
    );
    if (ok) {
      await settings.resetCalibrations();
      await display.resetCalibration();
      _toast('All calibrations reset');
    }
  }

  Future<void> clearHistory() async {
    final ok = await _confirm(
      'Clear history?',
      'All saved measurements will be deleted.',
    );
    if (ok) {
      await _history.clear();
      _toast('History cleared');
    }
  }

  Future<bool> _confirm(String title, String body) async {
    final r = await Get.dialog<bool>(
      AlertDialog(
        title: Text(title),
        content: Text(body),
        actions: [
          TextButton(
            onPressed: () => Get.back(result: false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Get.back(result: true),
            child: const Text('Confirm'),
          ),
        ],
      ),
    );
    return r == true;
  }

  void _toast(String msg) {
    Get.closeCurrentSnackbar();
    Get.snackbar(
      'Settings',
      msg,
      snackPosition: SnackPosition.BOTTOM,
      margin: const EdgeInsets.all(12),
      duration: const Duration(seconds: 2),
    );
  }
}
