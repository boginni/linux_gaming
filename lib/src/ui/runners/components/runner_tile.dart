import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

import '../../../domain/dto/entities/runners/runner_entity.dart';
import '../../../domain/dto/entities/runners/runner_kind_enum.dart';
import '../../../domain/dto/entities/runners/runner_location_enum.dart';
import '../../app/components/folder_path_widget.dart';

class RunnerTile extends StatelessWidget {
  const RunnerTile({
    super.key,
    required this.runner,
    required this.isBusy,
    required this.isAlreadyCopied,
    required this.onCopyToAppFolder,
    required this.onRemoveCopy,
    required this.onShowInFiles,
  });

  final RunnerEntity runner;
  final bool isBusy;
  final bool isAlreadyCopied;
  final VoidCallback onCopyToAppFolder;
  final VoidCallback onRemoveCopy;
  final VoidCallback onShowInFiles;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final kindLabel = switch (runner.kind) {
      RunnerKindEnum.proton => l10n.proton,
      RunnerKindEnum.wine => l10n.wine,
    };

    final isFromSteam = runner.location == RunnerLocationEnum.steam;
    final isIdle = isBusy == false;
    final isCopyButtonShown = isFromSteam && isAlreadyCopied == false && isIdle;
    final isCopiedChipShown = isFromSteam && isAlreadyCopied && isIdle;
    final isRemoveButtonShown = runner.isInAppFolder && isIdle;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 8, 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const Icon(Icons.wine_bar_outlined),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(runner.name),
                    Text(
                      '$kindLabel · ${runner.version ?? l10n.unknown_version}',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
              if (isBusy)
                const SizedBox.square(
                  dimension: 24,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
              if (isCopyButtonShown)
                OutlinedButton.icon(
                  onPressed: onCopyToAppFolder,
                  icon: const Icon(Icons.download_for_offline_outlined),
                  label: Text(l10n.copy_into_the_app),
                ),
              if (isCopiedChipShown)
                Chip(
                  avatar: const Icon(Icons.check, size: 16),
                  label: Text(l10n.copied),
                ),
              if (isRemoveButtonShown)
                TextButton.icon(
                  onPressed: onRemoveCopy,
                  icon: const Icon(Icons.delete_outline),
                  label: Text(l10n.remove_this_copy),
                ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.only(left: 40),
            child: FolderPathWidget(
              path: runner.folder,
              onShowInFiles: onShowInFiles,
            ),
          ),
        ],
      ),
    );
  }
}
