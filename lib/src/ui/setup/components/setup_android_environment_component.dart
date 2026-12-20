import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

import '../../../domain/dto/entities/android/android_environment_kind_enum.dart';
import '../../../domain/dto/entities/android/apk_info_entity.dart';
import '../../../domain/dto/entities/android/found_android_environments_entity.dart';
import 'android_environment_menu_section_widget.dart';
import 'android_environment_menu_button_widget.dart';
import 'android_environment_start_notice_widget.dart';
import 'android_environment_warnings_widget.dart';
import 'setup_search_prompt_widget.dart';
import 'setup_section_widget.dart';

class SetupAndroidEnvironmentComponent extends StatelessWidget {
  const SetupAndroidEnvironmentComponent({
    super.key,
    required this.apkInfo,
    required this.foundEnvironments,
    required this.runningEnvironmentIds,
    required this.selectedEnvironmentId,
    required this.isSearching,
    required this.onEnvironmentSelected,
    required this.onFindEnvironments,
  });

  final ApkInfoEntity? apkInfo;
  final FoundAndroidEnvironmentsEntity? foundEnvironments;
  final Set<String> runningEnvironmentIds;
  final String? selectedEnvironmentId;
  final bool isSearching;
  final ValueChanged<String> onEnvironmentSelected;
  final VoidCallback onFindEnvironments;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final apkInfo = this.apkInfo;
    final foundEnvironments = this.foundEnvironments;
    final environments = foundEnvironments?.environments ?? const [];

    if (apkInfo == null) {
      return SetupSectionWidget(
        title: l10n.android_environment,
        child: const LinearProgressIndicator(),
      );
    }

    if (foundEnvironments == null || environments.isEmpty) {
      return SetupSectionWidget(
        title: l10n.android_environment,
        child: SetupSearchPromptWidget(
          message: foundEnvironments == null
              ? l10n.no_android_environments_searched_yet
              : l10n.no_android_environments_found,
          buttonLabel: l10n.find_android_environments,
          isSearching: isSearching,
          onSearch: onFindEnvironments,
        ),
      );
    }

    final selectedEnvironment = environments
        .where((environment) => environment.id == selectedEnvironmentId)
        .firstOrNull;
    final isSelectedEnvironmentRunning = runningEnvironmentIds.contains(
      selectedEnvironmentId,
    );

    return SetupSectionWidget(
      title: l10n.android_environment,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: MenuAnchor(
                  menuChildren: [
                    for (final kind in AndroidEnvironmentKindEnum.values)
                      AndroidEnvironmentMenuSectionWidget(
                        kind: kind,
                        environments: foundEnvironments.ofKind(kind),
                        apkInfo: apkInfo,
                        selectedEnvironmentId: selectedEnvironmentId,
                        runningEnvironmentIds: runningEnvironmentIds,
                        onEnvironmentSelected: onEnvironmentSelected,
                      ),
                  ],
                  builder: (context, menuController, child) {
                    return AndroidEnvironmentMenuButtonWidget(
                      label:
                          selectedEnvironment?.name ??
                          l10n.choose_an_android_environment,
                      isRunning: isSelectedEnvironmentRunning,
                      onPressed: () {
                        if (menuController.isOpen) {
                          menuController.close();

                          return;
                        }

                        menuController.open();
                      },
                    );
                  },
                ),
              ),
              const SizedBox(width: 8),
              IconButton(
                tooltip: l10n.find_android_environments_again,
                onPressed: isSearching ? null : onFindEnvironments,
                icon: const Icon(Icons.refresh),
              ),
            ],
          ),
          if (selectedEnvironment != null)
            AndroidEnvironmentStartNoticeWidget(
              environment: selectedEnvironment,
              isRunning: isSelectedEnvironmentRunning,
            ),
          if (selectedEnvironment != null)
            AndroidEnvironmentWarningsWidget(
              warnings: apkInfo.warningsOn(selectedEnvironment),
            ),
        ],
      ),
    );
  }
}
