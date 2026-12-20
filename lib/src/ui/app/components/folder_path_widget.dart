import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

class FolderPathWidget extends StatelessWidget {
  const FolderPathWidget({
    super.key,
    required this.path,
    required this.onShowInFiles,
  });

  final String path;
  final VoidCallback onShowInFiles;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Row(
      children: [
        Expanded(
          child: SelectableText(
            path,
            maxLines: 1,
            style: theme.textTheme.bodySmall?.copyWith(
              fontFamily: 'monospace',
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ),
        IconButton(
          tooltip: context.l10n.show_in_files,
          visualDensity: VisualDensity.compact,
          iconSize: 18,
          onPressed: onShowInFiles,
          icon: const Icon(Icons.folder_open_outlined),
        ),
      ],
    );
  }
}
