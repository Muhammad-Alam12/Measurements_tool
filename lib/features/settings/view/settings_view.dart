import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/constants/app_info.dart';
import '../controller/settings_controller.dart';

class SettingsView extends GetView<SettingsController> {
  const SettingsView({super.key});

  @override
  Widget build(BuildContext context) {
    final s = controller.settings;
    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        padding: const EdgeInsets.only(bottom: 24),
        children: [
          const _Header('Appearance'),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Obx(
              () => SegmentedButton<ThemeMode>(
                segments: const [
                  ButtonSegment(
                    value: ThemeMode.system,
                    icon: Icon(Icons.brightness_auto_rounded),
                    label: Text('System'),
                  ),
                  ButtonSegment(
                    value: ThemeMode.light,
                    icon: Icon(Icons.light_mode_rounded),
                    label: Text('Light'),
                  ),
                  ButtonSegment(
                    value: ThemeMode.dark,
                    icon: Icon(Icons.dark_mode_rounded),
                    label: Text('Dark'),
                  ),
                ],
                selected: {s.themeMode.value},
                onSelectionChanged: (v) => controller.setTheme(v.first),
              ),
            ),
          ),
          const _Header('Units'),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Obx(
              () => SegmentedButton<bool>(
                segments: const [
                  ButtonSegment(value: true, label: Text('Metric (m, km/h)')),
                  ButtonSegment(
                    value: false,
                    label: Text('Imperial (ft, mph)'),
                  ),
                ],
                selected: {s.metric.value},
                onSelectionChanged: (v) => controller.setMetric(v.first),
              ),
            ),
          ),
          const _Header('Feedback'),
          Obx(
            () => SwitchListTile(
              secondary: const Icon(Icons.volume_up_rounded),
              title: const Text('Sounds'),
              subtitle: const Text('Compass ticks, level beep, detector alert'),
              value: s.sound.value,
              onChanged: controller.setSound,
            ),
          ),
          Obx(
            () => SwitchListTile(
              secondary: const Icon(Icons.vibration_rounded),
              title: const Text('Haptics'),
              subtitle: const Text('Vibrate when level or on key events'),
              value: s.haptics.value,
              onChanged: controller.setHaptics,
            ),
          ),
          Obx(
            () => SwitchListTile(
              secondary: const Icon(Icons.screen_lock_portrait_rounded),
              title: const Text('Keep screen on'),
              subtitle: const Text('While a measuring tool is open'),
              value: s.keepAwake.value,
              onChanged: controller.setKeepAwake,
            ),
          ),
          const _Header('Calibration'),
          Obx(
            () => ListTile(
              leading: const Icon(Icons.credit_card_rounded),
              title: const Text('Calibrate ruler'),
              subtitle: Text(
                controller.display.isCalibrated.value
                    ? 'Calibrated · ${controller.display.pxPerMm.value.toStringAsFixed(3)} px/mm'
                    : 'Using hardware estimate · tap to calibrate with a card',
              ),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: controller.calibrateRuler,
            ),
          ),
          ListTile(
            leading: const Icon(Icons.restart_alt_rounded),
            title: const Text('Reset ruler calibration'),
            onTap: controller.resetRuler,
          ),
          ListTile(
            leading: const Icon(Icons.tune_rounded),
            title: const Text('Reset all calibrations'),
            subtitle: const Text('Level, inclinometer, slope, sound'),
            onTap: controller.resetAllCalibrations,
          ),
          const _Header('Data'),
          ListTile(
            leading: const Icon(Icons.delete_sweep_rounded),
            title: const Text('Clear measurement history'),
            onTap: controller.clearHistory,
          ),
          const _Header('Legal'),
          ListTile(
            key: const ValueKey('legal-privacy'),
            leading: const Icon(Icons.privacy_tip_outlined),
            title: const Text('Privacy Policy'),
            trailing: const Icon(Icons.open_in_new_rounded, size: 20),
            onTap: controller.openPrivacy,
          ),
          ListTile(
            key: const ValueKey('legal-terms'),
            leading: const Icon(Icons.description_outlined),
            title: const Text('Terms & Conditions'),
            trailing: const Icon(Icons.open_in_new_rounded, size: 20),
            onTap: controller.openTerms,
          ),
          const _Header('About'),
          const ListTile(
            leading: Icon(Icons.info_outline_rounded),
            title: Text(AppInfo.name),
            subtitle: Text(
              'Version ${AppInfo.version} · Readings are estimates from consumer phone sensors and are not certified for professional or safety use.',
            ),
          ),
        ],
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header(this.text);
  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 4),
      child: Text(
        text.toUpperCase(),
        style: Theme.of(context).textTheme.labelMedium?.copyWith(
          color: Theme.of(context).colorScheme.primary,
          fontWeight: FontWeight.w700,
          letterSpacing: 1.1,
        ),
      ),
    );
  }
}
