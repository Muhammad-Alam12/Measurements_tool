import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../services/permission_service.dart';

/// Explains why a permission is needed and offers the right next step.
class PermissionView extends StatelessWidget {
  const PermissionView({
    super.key,
    required this.state,
    required this.icon,
    required this.title,
    required this.reason,
    required this.onRequest,
  });

  final PermState state;
  final IconData icon;
  final String title;
  final String reason;
  final VoidCallback onRequest;

  @override
  Widget build(BuildContext context) {
    if (state == PermState.checking) {
      return const Center(child: CircularProgressIndicator());
    }
    final permanently =
        state == PermState.permanentlyDenied || state == PermState.restricted;
    return _InfoState(
      icon: icon,
      title: title,
      message: permanently
          ? '$reason\n\nAccess was turned off. You can enable it in system settings.'
          : reason,
      action: permanently
          ? FilledButton.icon(
              onPressed: () => Get.find<PermissionService>().openSettings(),
              icon: const Icon(Icons.settings_rounded),
              label: const Text('Open settings'),
            )
          : FilledButton.icon(
              onPressed: onRequest,
              icon: const Icon(Icons.lock_open_rounded),
              label: const Text('Allow access'),
            ),
    );
  }
}

/// Shown when the device lacks a sensor or it stops reporting.
class SensorUnavailableView extends StatelessWidget {
  const SensorUnavailableView({
    super.key,
    required this.sensorName,
    this.message,
    this.onRetry,
    this.extra,
  });

  final String sensorName;
  final String? message;
  final VoidCallback? onRetry;
  final Widget? extra;

  @override
  Widget build(BuildContext context) {
    return _InfoState(
      icon: Icons.sensors_off_rounded,
      title: '$sensorName not available',
      message:
          message ??
          'This device does not seem to have a $sensorName, or it is not '
              'reporting data right now.',
      action: Column(
        children: [
          if (onRetry != null)
            OutlinedButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh_rounded),
              label: const Text('Try again'),
            ),
          if (extra != null) ...[const SizedBox(height: 12), extra!],
        ],
      ),
    );
  }
}

class _InfoState extends StatelessWidget {
  const _InfoState({
    required this.icon,
    required this.title,
    required this.message,
    required this.action,
  });

  final IconData icon;
  final String title;
  final String message;
  final Widget action;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: scheme.secondaryContainer,
                shape: BoxShape.circle,
              ),
              child: Icon(icon, size: 48, color: scheme.onSecondaryContainer),
            ),
            const SizedBox(height: 24),
            Text(
              title,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 12),
            Text(
              message,
              textAlign: TextAlign.center,
              style: Theme.of(
                context,
              ).textTheme.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
            ),
            const SizedBox(height: 24),
            action,
          ],
        ),
      ),
    );
  }
}
