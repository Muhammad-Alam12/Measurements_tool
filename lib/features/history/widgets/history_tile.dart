import 'package:flutter/material.dart';

import '../../../core/constants/tools.dart';
import '../../../core/models/history_entry.dart';
import '../../../core/utils/formatters.dart';

class HistoryTile extends StatelessWidget {
  const HistoryTile({
    super.key,
    required this.entry,
    required this.onCopy,
    required this.onShare,
    required this.onDelete,
  });

  final HistoryEntry entry;
  final VoidCallback onCopy;
  final VoidCallback onShare;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final tool = Tools.all.where((t) => t.id == entry.toolId).firstOrNull;
    final scheme = Theme.of(context).colorScheme;
    return Dismissible(
      key: ValueKey(entry.id),
      direction: DismissDirection.endToStart,
      onDismissed: (_) => onDelete(),
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 24),
        color: scheme.errorContainer,
        child: Icon(Icons.delete_rounded, color: scheme.onErrorContainer),
      ),
      child: ListTile(
        onTap: onCopy,
        leading: CircleAvatar(
          backgroundColor: (tool?.color ?? scheme.primary).withValues(
            alpha: 0.15,
          ),
          child: Icon(
            tool?.icon ?? Icons.straighten_rounded,
            color: tool?.color ?? scheme.primary,
          ),
        ),
        title: Text(
          entry.value,
          style: const TextStyle(fontWeight: FontWeight.w700),
        ),
        subtitle: Text(
          [
            entry.toolName,
            if (entry.details != null && entry.details!.isNotEmpty)
              entry.details!,
            Fmt.dateTime(entry.createdAt),
          ].join('\n'),
        ),
        isThreeLine: true,
        trailing: PopupMenuButton<String>(
          onSelected: (v) {
            switch (v) {
              case 'copy':
                onCopy();
              case 'share':
                onShare();
              case 'delete':
                onDelete();
            }
          },
          itemBuilder: (_) => const [
            PopupMenuItem(
              value: 'copy',
              child: ListTile(
                leading: Icon(Icons.copy_rounded),
                title: Text('Copy'),
              ),
            ),
            PopupMenuItem(
              value: 'share',
              child: ListTile(
                leading: Icon(Icons.share_rounded),
                title: Text('Share'),
              ),
            ),
            PopupMenuItem(
              value: 'delete',
              child: ListTile(
                leading: Icon(Icons.delete_outline_rounded),
                title: Text('Delete'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
