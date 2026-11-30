import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../app/theme/app_theme.dart';
import '../../../core/widgets/readout.dart';
import '../../../core/widgets/state_views.dart';
import '../../../core/widgets/tool_scaffold.dart';
import '../controller/compass_controller.dart';
import '../widgets/compass_dial.dart';

class CompassView extends GetView<CompassController> {
  const CompassView({super.key});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return ToolScaffold(
      title: 'Compass',
      onSave: controller.save,
      info:
          'Hold the phone flat, away from metal, magnets and electronics. '
          'The heading is MAGNETIC north from the phone\'s magnetometer. True '
          '(geographic) north differs by the local magnetic declination; enter '
          'it below (east positive, e.g. Islamabad ≈ +3°) to show true heading.\n\n'
          'Sounds: a tick every N degrees and a chime when you pass N, E, S or W.',
      actions: [
        Obx(
          () => IconButton(
            tooltip: controller.soundOn.value ? 'Mute' : 'Sound on',
            onPressed: controller.toggleSound,
            icon: Icon(
              controller.soundOn.value
                  ? Icons.volume_up_rounded
                  : Icons.volume_off_rounded,
            ),
          ),
        ),
      ],
      body: Obx(() {
        if (controller.loading.value) {
          return const Center(child: CircularProgressIndicator());
        }
        if (!controller.available.value) {
          return SensorUnavailableView(
            sensorName: 'Magnetometer',
            message:
                'A compass needs a magnetic sensor. This device does not '
                'report one, or it is not responding.',
            onRetry: controller.retry,
          );
        }
        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Obx(
              () => BigReadout(
                value: '${controller.displayHeading.round() % 360}°',
                unit: controller.cardinal,
                caption:
                    '${controller.showTrue.value ? 'True' : 'Magnetic'} heading'
                    '${controller.locked.value ? ' · LOCKED' : ''}',
              ),
            ),
            const SizedBox(height: 8),
            Obx(() => CompassDial(heading: controller.displayHeading)),
            Obx(() {
              if (!controller.needsCalibration) return const SizedBox.shrink();
              return Card(
                color: AppTheme.warn.withValues(alpha: 0.15),
                child: const ListTile(
                  leading: Icon(
                    Icons.all_inclusive_rounded,
                    color: AppTheme.warn,
                  ),
                  title: Text('Low accuracy'),
                  subtitle: Text(
                    'Move the phone in a figure-8 a few times to recalibrate, away from metal.',
                  ),
                ),
              );
            }),
            const SizedBox(height: 8),
            SectionCard(
              title: 'Tick sound every',
              child: Obx(
                () => SegmentedButton<int>(
                  segments: const [
                    ButtonSegment(value: 5, label: Text('5°')),
                    ButtonSegment(value: 10, label: Text('10°')),
                    ButtonSegment(value: 15, label: Text('15°')),
                    ButtonSegment(value: 30, label: Text('30°')),
                  ],
                  selected: {controller.tickStep.value},
                  onSelectionChanged: (s) => controller.setTickStep(s.first),
                ),
              ),
            ),
            const SizedBox(height: 8),
            SectionCard(
              title: 'True north',
              child: Obx(
                () => Column(
                  children: [
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('Show true heading'),
                      subtitle: Text(
                        'Declination ${controller.declination.value >= 0 ? '+' : ''}${controller.declination.value.toStringAsFixed(1)}°',
                      ),
                      value: controller.showTrue.value,
                      onChanged: (v) => controller.showTrue.value = v,
                    ),
                    Slider(
                      min: -30,
                      max: 30,
                      divisions: 120,
                      value: controller.declination.value,
                      label: controller.declination.value.toStringAsFixed(1),
                      onChanged: controller.setDeclination,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 8),
            Obx(
              () => Row(
                children: [
                  StatTile(
                    label: 'ACCURACY',
                    value: controller.accuracy.value == null
                        ? 'n/a'
                        : '±${controller.accuracy.value!.abs().toStringAsFixed(0)}°',
                  ),
                  Expanded(
                    child: FilledButton.tonalIcon(
                      onPressed: controller.toggleLock,
                      icon: Icon(
                        controller.locked.value
                            ? Icons.lock_rounded
                            : Icons.lock_open_rounded,
                      ),
                      label: Text(
                        controller.locked.value ? 'Unlock' : 'Lock heading',
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Readings are affected by nearby metal, magnets, speakers and phone cases with magnetic clasps.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 12, color: scheme.onSurfaceVariant),
            ),
          ],
        );
      }),
    );
  }
}
