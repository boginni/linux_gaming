import 'package:flutter/material.dart';

import '../../../domain/dto/entities/library/game_file_kind_enum.dart';
import '../controllers/setup_store.dart';
import 'setup_android_environment_component.dart';
import 'setup_location_component.dart';
import 'setup_runner_component.dart';

class SetupGeneralTabComponent extends StatelessWidget {
  const SetupGeneralTabComponent({
    super.key,
    required this.state,
    required this.copiesToGamesFolder,
    required this.gamesFolder,
    required this.selectedRunnerFolder,
    required this.selectedAndroidEnvironmentId,
    required this.onCopiesToGamesFolderChanged,
    required this.onChangeGamesFolder,
    required this.onShowInFiles,
    required this.onRunnerSelected,
    required this.onFindRunners,
    required this.onAndroidEnvironmentSelected,
    required this.onFindAndroidEnvironments,
  });

  final SetupStoreSuccessState state;
  final bool copiesToGamesFolder;
  final String? gamesFolder;
  final String? selectedRunnerFolder;
  final String? selectedAndroidEnvironmentId;
  final ValueChanged<bool> onCopiesToGamesFolderChanged;
  final VoidCallback onChangeGamesFolder;
  final ValueChanged<String> onShowInFiles;
  final ValueChanged<String> onRunnerSelected;
  final VoidCallback onFindRunners;
  final ValueChanged<String> onAndroidEnvironmentSelected;
  final VoidCallback onFindAndroidEnvironments;

  @override
  Widget build(BuildContext context) {
    final gameFile = state.gameFile;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        switch (gameFile.kind) {
          GameFileKindEnum.windows => SetupRunnerComponent(
            foundRunners: state.foundRunners,
            selectedRunnerFolder: selectedRunnerFolder,
            isSearching: state.isSearching,
            onRunnerSelected: onRunnerSelected,
            onFindRunners: onFindRunners,
          ),
          GameFileKindEnum.android => SetupAndroidEnvironmentComponent(
            apkInfo: state.apkInfo,
            foundEnvironments: state.foundAndroidEnvironments,
            runningEnvironmentIds: state.runningAndroidEnvironmentIds,
            selectedEnvironmentId: selectedAndroidEnvironmentId,
            isSearching: state.isSearching,
            onEnvironmentSelected: onAndroidEnvironmentSelected,
            onFindEnvironments: onFindAndroidEnvironments,
          ),
        },
        SetupLocationComponent(
          gameFolder: gameFile.folder,
          gamesFolder: gamesFolder,
          folderSummary: state.folderSummary,
          copiesToGamesFolder: copiesToGamesFolder,
          onCopiesToGamesFolderChanged: onCopiesToGamesFolderChanged,
          onChangeGamesFolder: onChangeGamesFolder,
          onShowInFiles: onShowInFiles,
        ),
      ],
    );
  }
}
