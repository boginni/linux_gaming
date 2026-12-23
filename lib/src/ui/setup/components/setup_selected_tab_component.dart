import 'package:flutter/material.dart';

import '../../../domain/dto/entities/library/window_mode_enum.dart';
import '../controllers/setup_store.dart';
import '../controllers/setup_tab_enum.dart';
import 'apk_info_component.dart';
import 'setup_advanced_tab_component.dart';
import 'setup_general_tab_component.dart';
import 'setup_window_tab_component.dart';

class SetupSelectedTabComponent extends StatelessWidget {
  const SetupSelectedTabComponent({
    super.key,
    required this.selectedTab,
    required this.state,
    required this.store,
    required this.onCopiesToGamesFolderChanged,
    required this.onChangeGamesFolder,
    required this.onShowInFiles,
    required this.onRunnerSelected,
    required this.onFindRunners,
    required this.onAndroidEnvironmentSelected,
    required this.onFindAndroidEnvironments,
    required this.onWindowModeChanged,
    required this.onWindowSizeChosen,
    required this.onUsesMangoHudChanged,
    required this.onUsesGameModeChanged,
    required this.onLaunchOptionsTyped,
    required this.onCopyLaunchCommand,
  });

  final SetupTabEnum selectedTab;
  final SetupStoreSuccessState state;
  final SetupStore store;
  final ValueChanged<bool> onCopiesToGamesFolderChanged;
  final VoidCallback onChangeGamesFolder;
  final ValueChanged<String> onShowInFiles;
  final ValueChanged<String> onRunnerSelected;
  final VoidCallback onFindRunners;
  final ValueChanged<String> onAndroidEnvironmentSelected;
  final VoidCallback onFindAndroidEnvironments;
  final ValueChanged<WindowModeEnum> onWindowModeChanged;
  final void Function({required int width, required int height})
  onWindowSizeChosen;
  final ValueChanged<bool> onUsesMangoHudChanged;
  final ValueChanged<bool> onUsesGameModeChanged;
  final ValueChanged<String> onLaunchOptionsTyped;
  final VoidCallback onCopyLaunchCommand;

  @override
  Widget build(BuildContext context) {
    final apkInfo = state.apkInfo;

    return switch (selectedTab) {
      SetupTabEnum.general => SetupGeneralTabComponent(
        state: state,
        copiesToGamesFolder: store.copiesToGamesFolder,
        gamesFolder: store.gamesFolder,
        selectedRunnerFolder: store.selectedRunnerFolder,
        selectedAndroidEnvironmentId: store.selectedAndroidEnvironmentId,
        onCopiesToGamesFolderChanged: onCopiesToGamesFolderChanged,
        onChangeGamesFolder: onChangeGamesFolder,
        onShowInFiles: onShowInFiles,
        onRunnerSelected: onRunnerSelected,
        onFindRunners: onFindRunners,
        onAndroidEnvironmentSelected: onAndroidEnvironmentSelected,
        onFindAndroidEnvironments: onFindAndroidEnvironments,
      ),
      SetupTabEnum.windowAndPerformance => SetupWindowTabComponent(
        windowMode: store.windowMode,
        windowWidth: store.windowWidth,
        windowHeight: store.windowHeight,
        usesMangoHud: store.usesMangoHud,
        usesGameMode: store.usesGameMode,
        onWindowModeChanged: onWindowModeChanged,
        onWindowSizeChosen: onWindowSizeChosen,
        onUsesMangoHudChanged: onUsesMangoHudChanged,
        onUsesGameModeChanged: onUsesGameModeChanged,
      ),
      SetupTabEnum.advanced => SetupAdvancedTabComponent(
        launchArguments: store.launchArguments,
        environmentVariableLines: store.environmentVariableLines,
        launchCommandPreview: store.launchCommandPreview,
        onLaunchOptionsTyped: onLaunchOptionsTyped,
        onCopyLaunchCommand: onCopyLaunchCommand,
      ),
      SetupTabEnum.appDetails =>
        apkInfo == null
            ? const LinearProgressIndicator()
            : ApkInfoComponent(apkInfo: apkInfo),
    };
  }
}
