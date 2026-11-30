import 'package:flutter/material.dart';

/// Common chrome for every tool screen: title, optional save + info actions.
class ToolScaffold extends StatelessWidget {
  const ToolScaffold({
    super.key,
    required this.title,
    required this.body,
    this.onSave,
    this.info,
    this.actions = const [],
    this.extendBodyBehindAppBar = false,
    this.floatingActionButton,
    this.backgroundColor,
  });

  final String title;
  final Widget body;
  final VoidCallback? onSave;
  final String? info;
  final List<Widget> actions;
  final bool extendBodyBehindAppBar;
  final Widget? floatingActionButton;
  final Color? backgroundColor;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundColor,
      extendBodyBehindAppBar: extendBodyBehindAppBar,
      appBar: AppBar(
        title: Text(title),
        backgroundColor: extendBodyBehindAppBar ? Colors.transparent : null,
        actions: [
          ...actions,
          if (info != null)
            IconButton(
              tooltip: 'How to use',
              icon: const Icon(Icons.info_outline_rounded),
              onPressed: () => showModalBottomSheet<void>(
                context: context,
                showDragHandle: true,
                builder: (_) => SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'How to use',
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                        const SizedBox(height: 12),
                        Text(
                          info!,
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          if (onSave != null)
            IconButton(
              tooltip: 'Save to history',
              icon: const Icon(Icons.bookmark_add_outlined),
              onPressed: onSave,
            ),
        ],
      ),
      floatingActionButton: floatingActionButton,
      body: body,
    );
  }
}
