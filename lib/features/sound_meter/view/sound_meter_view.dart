import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/services/permission_service.dart';
import '../../../core/widgets/live_line_chart.dart';
import '../../../core/widgets/readout.dart';
import '../../../core/widgets/state_views.dart';
import '../../../core/widgets/tool_scaffold.dart';
import '../controller/sound_meter_controller.dart';
import '../widgets/db_gauge.dart';

class SoundMeterView extends GetView<SoundMeterController> {
  const SoundMeterView({super.key});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return ToolScaffold(
      title: 'Sound Meter',
      onSave: controller.save,
      info:
          'Measures sound pressure from the microphone (unweighted dB '
          'estimate). Phone microphones and their automatic gain differ, so '
          'use the calibration offset to match a reference meter. Audio is '
          'processed live and never recorded.',
      body: Obx(() {
        if (controller.permission.value != PermState.granted) {
          return PermissionView(
            state: controller.permission.value,
            icon: Icons.mic_rounded,
            title: 'Microphone access needed',
            reason:
                'The sound meter listens to ambient noise levels. Nothing is recorded or stored.',
            onRequest: controller.requestAndStart,
          );
        }
        if (!controller.available.value) {
          return SensorUnavailableView(
            sensorName: 'Microphone',
            onRetry: controller.start,
          );
        }
        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Obx(() {
              controller.tick.value;
              final s = controller.stats;
              return Column(
                children: [
                  DbGauge(value: controller.db.value),
                  BigReadout(
                    value: controller.db.value.toStringAsFixed(1),
                    unit: 'dB',
                    caption: controller.recording.value
                        ? controller.describe(controller.db.value)
                        : 'PAUSED',
                  ),
                  const SizedBox(height: 12),
                  MinAvgMaxRow(
                    min: s.hasData ? s.min.toStringAsFixed(0) : '--',
                    avg: s.hasData ? s.avg.toStringAsFixed(0) : '--',
                    max: s.hasData ? s.max.toStringAsFixed(0) : '--',
                  ),
                  Row(
                    children: [
                      StatTile(
                        label: 'PEAK',
                        value: '${controller.peak.value.toStringAsFixed(0)} dB',
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  SectionCard(
                    title: 'Live',
                    child: LiveLineChart(
                      samples: s.samples,
                      minY: 20,
                      maxY: 120,
                      color: const Color(0xFFEC407A),
                      threshold: 85,
                    ),
                  ),
                ],
              );
            }),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: Obx(
                    () => FilledButton.tonalIcon(
                      onPressed: controller.toggle,
                      icon: Icon(
                        controller.recording.value
                            ? Icons.pause_rounded
                            : Icons.play_arrow_rounded,
                      ),
                      label: Text(
                        controller.recording.value ? 'Pause' : 'Resume',
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: controller.reset,
                    icon: const Icon(Icons.restart_alt_rounded),
                    label: const Text('Reset'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            SectionCard(
              title: 'Calibration offset',
              child: Obx(
                () => Row(
                  children: [
                    Expanded(
                      child: Slider(
                        min: -20,
                        max: 20,
                        divisions: 80,
                        value: controller.offset.value,
                        label:
                            '${controller.offset.value >= 0 ? '+' : ''}${controller.offset.value.toStringAsFixed(1)} dB',
                        onChanged: controller.setOffset,
                      ),
                    ),
                    Text(
                      '${controller.offset.value >= 0 ? '+' : ''}${controller.offset.value.toStringAsFixed(1)} dB',
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 8),
            SectionCard(
              title: 'Reference levels',
              child: Text(
                '30 dB  whisper, quiet bedroom\n'
                '40 dB  library, quiet office\n'
                '60 dB  normal conversation\n'
                '70 dB  vacuum cleaner, busy road\n'
                '85 dB  hearing damage possible after 8 h\n'
                '100 dB motorcycle, power tools\n'
                '120 dB concert, thunder (pain threshold)',
                style: TextStyle(color: scheme.onSurfaceVariant, height: 1.6),
              ),
            ),
          ],
        );
      }),
    );
  }
}
