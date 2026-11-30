import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../app/theme/app_theme.dart';
import '../../../core/services/permission_service.dart';
import '../../../core/widgets/readout.dart';
import '../../../core/widgets/state_views.dart';
import '../../../core/widgets/tool_scaffold.dart';
import '../controller/speedometer_controller.dart';
import '../widgets/speed_gauge.dart';

class SpeedometerView extends GetView<SpeedometerController> {
  const SpeedometerView({super.key});

  @override
  Widget build(BuildContext context) {
    return ToolScaffold(
      title: 'Speed & Altitude',
      onSave: controller.save,
      info:
          'Uses GPS (geolocator). Speed comes from the satellite fix and is '
          'most accurate outdoors with a clear sky view. GPS altitude is height '
          'above the WGS-84 ellipsoid (not mean sea level), so expect '
          '±10–30 m difference from map elevations.\n\nThe trip counter accumulates distance only '
          'while you move.',
      body: Obx(() {
        if (controller.permission.value != PermState.granted) {
          return PermissionView(
            state: controller.permission.value,
            icon: Icons.location_on_rounded,
            title: 'Location access needed',
            reason:
                'GPS speed and altitude need your location while the app is open. It is never stored or shared.',
            onRequest: controller.requestAndStart,
          );
        }
        if (!controller.serviceEnabled.value) {
          return SensorUnavailableView(
            sensorName: 'Location service',
            message: 'Location (GPS) is turned off on this device.',
            onRetry: controller.requestAndStart,
            extra: FilledButton.icon(
              onPressed: controller.openLocationSettings,
              icon: const Icon(Icons.settings_rounded),
              label: const Text('Turn on location'),
            ),
          );
        }
        if (controller.error.value != null) {
          return SensorUnavailableView(
            sensorName: 'GPS',
            message: controller.error.value,
            onRetry: controller.requestAndStart,
          );
        }
        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            SizedBox(
              width: double.infinity,
              child: Obx(
                () => SegmentedButton<SpeedUnit>(
                  segments: [
                    for (final u in SpeedUnit.values)
                      ButtonSegment(value: u, label: Text(u.label)),
                  ],
                  selected: {controller.unit.value},
                  onSelectionChanged: (s) => controller.setUnit(s.first),
                ),
              ),
            ),
            const SizedBox(height: 8),
            Obx(
              () => Stack(
                children: [
                  SpeedGauge(
                    value: controller.speed,
                    max: controller.unit.value.gaugeMax,
                    unit: controller.unit.value.label,
                  ),
                  if (controller.waitingForFix.value)
                    const Positioned(
                      bottom: 8,
                      left: 0,
                      right: 0,
                      child: Center(
                        child: Chip(
                          avatar: SizedBox(
                            width: 14,
                            height: 14,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          ),
                          label: Text('Waiting for GPS fix…'),
                        ),
                      ),
                    ),
                ],
              ),
            ),
            Obx(
              () => Row(
                children: [
                  StatTile(
                    label: 'MAX',
                    value:
                        '${controller.maxSpeed.toStringAsFixed(1)} ${controller.unit.value.label}',
                  ),
                  StatTile(
                    label: 'AVG',
                    value:
                        '${controller.unit.value.fromMs(controller.avgSpeedMs).toStringAsFixed(1)} ${controller.unit.value.label}',
                  ),
                ],
              ),
            ),
            Obx(
              () => Row(
                children: [
                  StatTile(
                    label: 'ALTITUDE',
                    value: controller.altitudeText,
                    highlight: true,
                    icon: Icons.terrain_rounded,
                  ),
                  StatTile(
                    label: 'TRIP',
                    value: controller.distanceText,
                    icon: Icons.route_rounded,
                  ),
                ],
              ),
            ),
            Obx(
              () => Row(
                children: [
                  StatTile(
                    label: 'TIME',
                    value: controller.elapsedText,
                    icon: Icons.timer_outlined,
                  ),
                  StatTile(
                    label: 'HEADING',
                    value: '${controller.heading.value.toStringAsFixed(0)}°',
                    icon: Icons.navigation_rounded,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 4),
            Obx(() {
              final acc = controller.accuracyM.value;
              final color = acc == 0
                  ? null
                  : (acc < 10
                        ? AppTheme.ok
                        : acc < 30
                        ? AppTheme.warn
                        : AppTheme.danger);
              return ListTile(
                dense: true,
                leading: Icon(Icons.gps_fixed_rounded, color: color),
                title: Text(
                  acc == 0
                      ? 'GPS accuracy: --'
                      : 'GPS accuracy ±${controller.metric ? '${acc.toStringAsFixed(0)} m' : '${(acc * 3.28084).toStringAsFixed(0)} ft'}',
                ),
                subtitle: controller.altitudeAccuracy.value > 0
                    ? Text(
                        'Altitude accuracy ±${controller.altitudeAccuracy.value.toStringAsFixed(0)} m',
                      )
                    : null,
              );
            }),
            Row(
              children: [
                Expanded(
                  child: Obx(
                    () => FilledButton.tonalIcon(
                      onPressed: controller.toggleRunning,
                      icon: Icon(
                        controller.running.value
                            ? Icons.pause_rounded
                            : Icons.play_arrow_rounded,
                      ),
                      label: Text(
                        controller.running.value ? 'Pause' : 'Resume',
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: controller.resetTrip,
                    icon: const Icon(Icons.restart_alt_rounded),
                    label: const Text('Reset trip'),
                  ),
                ),
              ],
            ),
          ],
        );
      }),
    );
  }
}
