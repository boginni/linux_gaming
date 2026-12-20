import 'package:flutter/material.dart';

import '../../../domain/dto/entities/runners/found_runners_entity.dart';
import '../../../domain/dto/entities/runners/runner_entity.dart';
import '../../../domain/dto/entities/runners/runner_location_enum.dart';
import 'app_runners_folder_component.dart';
import 'runners_location_group_component.dart';
import 'umu_launcher_status_component.dart';

class RunnersSuccessComponent extends StatelessWidget {
  const RunnersSuccessComponent({
    super.key,
    required this.foundRunners,
    required this.appRunnersFolder,
    required this.busyRunnerFolders,
    required this.onCopyToAppFolder,
    required this.onRemoveCopy,
    required this.onShowInFiles,
  });

  final FoundRunnersEntity foundRunners;
  final String? appRunnersFolder;
  final Set<String> busyRunnerFolders;
  final ValueChanged<RunnerEntity> onCopyToAppFolder;
  final ValueChanged<RunnerEntity> onRemoveCopy;
  final ValueChanged<String> onShowInFiles;

  @override
  Widget build(BuildContext context) {
    final runners = foundRunners.runners;
    final appRunnersFolder = this.appRunnersFolder;
    final copiedRunnerNames = {
      for (final runner in runners.where((runner) => runner.isInAppFolder))
        runner.name,
    };

    final locationsWithRunners = RunnerLocationEnum.values.where(
      (location) => runners.any((runner) => runner.location == location),
    );

    final runnerGroups = [
      for (final location in locationsWithRunners)
        RunnersLocationGroupComponent(
          location: location,
          runners: runners
              .where((runner) => runner.location == location)
              .toList(),
          busyRunnerFolders: busyRunnerFolders,
          copiedRunnerNames: copiedRunnerNames,
          onCopyToAppFolder: onCopyToAppFolder,
          onRemoveCopy: onRemoveCopy,
          onShowInFiles: onShowInFiles,
        ),
    ];

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        UmuLauncherStatusComponent(
          umuLauncherVersion: foundRunners.umuLauncherVersion,
        ),
        if (appRunnersFolder != null)
          AppRunnersFolderComponent(
            appRunnersFolder: appRunnersFolder,
            onShowInFiles: () => onShowInFiles(appRunnersFolder),
          ),
        ...runnerGroups,
      ],
    );
  }
}
