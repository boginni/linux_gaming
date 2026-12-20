import 'package:flutter/material.dart';

import '../../../domain/dto/entities/library/game_file_kind_enum.dart';
import '../../../domain/dto/entities/library/window_mode_enum.dart';
import '../controllers/setup_store.dart';
import '../controllers/setup_tab_enum.dart';
import 'apk_info_component.dart';
import 'setup_actions_footer_component.dart';
import 'setup_advanced_tab_component.dart';
import 'setup_general_tab_component.dart';
import 'setup_header_component.dart';
import 'setup_tabs_widget.dart';
import 'setup_window_tab_component.dart';

class SetupSuccessComponent extends StatelessWidget {
  const SetupSuccessComponent({
    super.key,
    required this.state,
    required this.store,
    required this.onTabSelected,
    required this.onLookForIcon,
    required this.onChooseIcon,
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
    required this.onAddToLibrary,
    required this.onJustPlay,
    required this.onAddAndPlay,
  });

  final SetupStoreSuccessState state;
  final SetupStore store;
  final ValueChanged<SetupTabEnum> onTabSelected;
  final VoidCallback onLookForIcon;
  final VoidCallback onChooseIcon;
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
  final VoidCallback onAddToLibrary;
  final VoidCallback onJustPlay;
  final VoidCallback onAddAndPlay;

  @override
  Widget build(BuildContext context) {
    final gameFile = state.gameFile;
    final apkInfo = state.apkInfo;
    final tabs = switch (gameFile.kind) {
      GameFileKindEnum.windows => const [
        SetupTabEnum.general,
        SetupTabEnum.windowAndPerformance,
        SetupTabEnum.advanced,
      ],
      GameFileKindEnum.android => const [
        SetupTabEnum.general,
        SetupTabEnum.appDetails,
      ],
    };

    final selectedTab = tabs.contains(store.selectedTab)
        ? store.selectedTab
        : SetupTabEnum.general;

    final canPlay = switch (gameFile.kind) {
      GameFileKindEnum.windows => store.selectedRunnerFolder != null,
      GameFileKindEnum.android =>
        apkInfo != null && store.selectedAndroidEnvironmentId != null,
    };

    final selectedTabContent = switch (selectedTab) {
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
      ),
      SetupTabEnum.appDetails =>
        apkInfo == null
            ? const LinearProgressIndicator()
            : ApkInfoComponent(apkInfo: apkInfo),
    };

    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 860),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 16, 24, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SetupHeaderComponent(
                gameFile: gameFile,
                icon: store.icon,
                nameInLibrary: store.nameInLibrary,
                isLookingForIcon: store.isLookingForIcon,
                onLookForIcon: onLookForIcon,
                onChooseIcon: onChooseIcon,
              ),
              const SizedBox(height: 8),
              SetupTabsWidget(
                tabs: tabs,
                selectedTab: selectedTab,
                onTabSelected: onTabSelected,
              ),
              const SizedBox(height: 16),
              Expanded(
                child: SingleChildScrollView(child: selectedTabContent),
              ),
              SetupActionsFooterComponent(
                isWorking: state.isWorking,
                canPlay: canPlay,
                isInLibrary: state.isInLibrary,
                copyProgress: state.copyProgress,
                actionFailure: state.actionFailure,
                onAddToLibrary: onAddToLibrary,
                onJustPlay: onJustPlay,
                onAddAndPlay: onAddAndPlay,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
