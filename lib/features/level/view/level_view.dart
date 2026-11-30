import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../app/theme/app_theme.dart';
import '../../../core/widgets/state_views.dart';
import '../../../core/widgets/tool_scaffold.dart';
import '../controller/level_controller.dart';
import '../widgets/bubble_widgets.dart';

class LevelView extends GetView<LevelController> {
  const LevelView({super.key});

  @override
  Widget build(BuildContext context) {
    return ToolScaffold(
      title: 'Bubble Level',
      onSave: controller.save,
      info:
          'Surface mode: lay the phone flat; the round bubble and two bar '
          'vials show tilt on both axes.\nEdge mode: stand the phone on any '
          'edge against a shelf, frame or wall.\n\nWithin ±0.5° the level turns '
          'green with a beep and vibration. Calibrate on a known level surface '
          '(or flip-test: measure, rotate 180°, average) to cancel case bumps.',
      actions: [
        Obx(
          () => IconButton(
            tooltip: controller.alertsOn.value
                ? 'Mute level alert'
                : 'Enable level alert',
            onPressed: controller.alertsOn.toggle,
            icon: Icon(
              controller.alertsOn.value
                  ? Icons.notifications_active_rounded
                  : Icons.notifications_off_rounded,
            ),
          ),
        ),
      ],
      body: Obx(() {
        if (!controller.available.value) {
          return SensorUnavailableView(
            sensorName: 'Accelerometer',
            onRetry: controller.retry,
          );
        }
        return Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: SizedBox(
                width: double.infinity,
                child: Obx(
                  () => SegmentedButton<LevelMode>(
                    segments: const [
                      ButtonSegment(
                        value: LevelMode.surface,
                        icon: Icon(Icons.crop_square_rounded),
                        label: Text('Surface'),
                      ),
                      ButtonSegment(
                        value: LevelMode.edge,
                        icon: Icon(Icons.stay_current_portrait_rounded),
                        label: Text('Edge'),
                      ),
                    ],
                    selected: {controller.mode.value},
                    onSelectionChanged: (s) => controller.setMode(s.first),
                  ),
                ),
              ),
            ),
            Expanded(
              child: Obx(
                () => controller.mode.value == LevelMode.surface
                    ? _SurfaceLevel(controller: controller)
                    : _EdgeLevel(controller: controller),
              ),
            ),
            SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                child: Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: controller.resetCalibration,
                        child: const Text('Reset'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      flex: 2,
                      child: FilledButton.icon(
                        onPressed: controller.calibrate,
                        icon: const Icon(Icons.adjust_rounded),
                        label: const Text('Calibrate here'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        );
      }),
    );
  }
}

class _Status extends StatelessWidget {
  const _Status({required this.level, required this.text});
  final bool level;
  final String text;

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
      decoration: BoxDecoration(
        color: level
            ? AppTheme.ok
            : Theme.of(context).colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(30),
      ),
      child: Text(
        text,
        style: Theme.of(context).textTheme.titleLarge?.copyWith(
          fontWeight: FontWeight.w800,
          color: level ? Colors.white : null,
          fontFeatures: const [FontFeature.tabularFigures()],
        ),
      ),
    );
  }
}

class _SurfaceLevel extends StatelessWidget {
  const _SurfaceLevel({required this.controller});
  final LevelController controller;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Obx(() {
        final level = controller.isLevel.value;
        final r = controller.roll.value;
        final p = controller.pitch.value;
        return Column(
          children: [
            _Status(
              level: level,
              text: level
                  ? 'LEVEL'
                  : 'X ${r.toStringAsFixed(1)}°   Y ${p.toStringAsFixed(1)}°',
            ),
            const SizedBox(height: 16),
            Expanded(
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      children: [
                        Expanded(
                          child: Center(
                            child: CircularBubble(x: r, y: p, level: level),
                          ),
                        ),
                        const SizedBox(height: 16),
                        SizedBox(
                          height: 54,
                          child: BarBubble(
                            deg: r,
                            level: r.abs() <= LevelController.tolerance,
                            label: 'X',
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 16),
                  SizedBox(
                    width: 54,
                    child: BarBubble(
                      deg: p,
                      vertical: true,
                      level: p.abs() <= LevelController.tolerance,
                      label: 'Y',
                    ),
                  ),
                ],
              ),
            ),
          ],
        );
      }),
    );
  }
}

class _EdgeLevel extends StatelessWidget {
  const _EdgeLevel({required this.controller});
  final LevelController controller;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Obx(() {
        final level = controller.isLevel.value;
        final e = controller.edge.value;
        return Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _Status(
              level: level,
              text: level ? 'LEVEL' : '${e.abs().toStringAsFixed(1)}°',
            ),
            const SizedBox(height: 32),
            Transform.rotate(
              angle:
                  e * 3.1415926535 / 180, // keeps the line on the true horizon
              child: Container(
                height: 4,
                width: 240,
                color: level
                    ? AppTheme.ok
                    : Theme.of(context).colorScheme.primary,
              ),
            ),
            const SizedBox(height: 32),
            SizedBox(
              height: 54,
              child: BarBubble(deg: e, level: level),
            ),
            const SizedBox(height: 16),
            Text(
              'Stand the phone on its edge against the surface',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        );
      }),
    );
  }
}
