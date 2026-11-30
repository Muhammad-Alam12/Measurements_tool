import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../app/theme/app_theme.dart';
import '../../../core/services/permission_service.dart';

class PermissionTile extends StatelessWidget {
  const PermissionTile({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.state,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final PermState state;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final granted = state == PermState.granted;
    final blocked =
        state == PermState.permanentlyDenied || state == PermState.restricted;
    return Card(
      elevation: 0,
      color: Theme.of(context).colorScheme.surfaceContainerHighest,
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: CircleAvatar(child: Icon(icon)),
        title: Text(title),
        subtitle: Text(subtitle),
        trailing: granted
            ? const Icon(Icons.check_circle_rounded, color: AppTheme.ok)
            : TextButton(
                onPressed: blocked
                    ? () => Get.find<PermissionService>().openSettings()
                    : onTap,
                child: Text(blocked ? 'Settings' : 'Allow'),
              ),
      ),
    );
  }
}
