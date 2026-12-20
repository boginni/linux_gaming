import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

import '../../app/components/folder_path_widget.dart';

class AppRunnersFolderComponent extends StatelessWidget {
  const AppRunnersFolderComponent({
    super.key,
    required this.appRunnersFolder,
    required this.onShowInFiles,
  });

  final String appRunnersFolder;
  final VoidCallback onShowInFiles;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final textTheme = Theme.of(context).textTheme;

    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 16, 8, 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.info_outline),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    l10n.runners_are_used_where_they_are,
                    style: textTheme.titleSmall,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Padding(
              padding: const EdgeInsets.only(left: 36),
              child: Text(l10n.copy_into_the_app_keeps_it_working),
            ),
            const SizedBox(height: 8),
            Padding(
              padding: const EdgeInsets.only(left: 36),
              child: Text(
                l10n.copies_are_kept_in,
                style: textTheme.labelMedium,
              ),
            ),
            Padding(
              padding: const EdgeInsets.only(left: 36),
              child: FolderPathWidget(
                path: appRunnersFolder,
                onShowInFiles: onShowInFiles,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
