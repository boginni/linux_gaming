import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

import '../../../domain/dto/entities/runners/runner_entity.dart';
import '../../../domain/dto/entities/runners/runner_location_enum.dart';
import 'runner_tile.dart';

class RunnersLocationGroupComponent extends StatelessWidget {
  const RunnersLocationGroupComponent({
    super.key,
    required this.location,
    required this.runners,
    required this.busyRunnerFolders,
    required this.onCopyToAppFolder,
    required this.onRemoveCopy,
    required this.copiedRunnerNames,
    required this.onShowInFiles,
  });

  final RunnerLocationEnum location;
  final List<RunnerEntity> runners;
  final Set<String> busyRunnerFolders;
  final ValueChanged<RunnerEntity> onCopyToAppFolder;
  final ValueChanged<RunnerEntity> onRemoveCopy;
  final Set<String> copiedRunnerNames;
  final ValueChanged<String> onShowInFiles;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final textTheme = Theme.of(context).textTheme;
    final locationLabel = switch (location) {
      RunnerLocationEnum.appFolder => l10n.in_the_app_folder,
      RunnerLocationEnum.steam => l10n.from_steam,
      RunnerLocationEnum.system => l10n.installed_on_the_system,
    };

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 24, 16, 8),
          child: Text(locationLabel, style: textTheme.titleSmall),
        ),
        Card(
          clipBehavior: Clip.antiAlias,
          child: Column(
            children: [
              for (final runner in runners)
                RunnerTile(
                  runner: runner,
                  isBusy: busyRunnerFolders.contains(runner.folder),
                  onCopyToAppFolder: () => onCopyToAppFolder(runner),
                  onRemoveCopy: () => onRemoveCopy(runner),
                  isAlreadyCopied: copiedRunnerNames.contains(runner.name),
                  onShowInFiles: () => onShowInFiles(runner.folder),
                ),
            ],
          ),
        ),
      ],
    );
  }
}
