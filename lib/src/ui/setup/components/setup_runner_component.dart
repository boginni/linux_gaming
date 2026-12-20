import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

import '../../../domain/dto/entities/runners/found_runners_entity.dart';
import '../../../domain/dto/entities/runners/runner_location_enum.dart';
import 'runner_menu_section_widget.dart';
import 'setup_search_prompt_widget.dart';
import 'setup_section_widget.dart';

class SetupRunnerComponent extends StatelessWidget {
  const SetupRunnerComponent({
    super.key,
    required this.foundRunners,
    required this.selectedRunnerFolder,
    required this.isSearching,
    required this.onRunnerSelected,
    required this.onFindRunners,
  });

  final FoundRunnersEntity? foundRunners;
  final String? selectedRunnerFolder;
  final bool isSearching;
  final ValueChanged<String> onRunnerSelected;
  final VoidCallback onFindRunners;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final foundRunners = this.foundRunners;
    final usableRunners = foundRunners?.usableRunners ?? const [];

    if (foundRunners == null || usableRunners.isEmpty) {
      return SetupSectionWidget(
        title: l10n.runner,
        child: SetupSearchPromptWidget(
          message: foundRunners == null
              ? l10n.no_runners_searched_yet
              : l10n.no_proton_or_wine_to_run_it,
          buttonLabel: l10n.find_runners,
          isSearching: isSearching,
          onSearch: onFindRunners,
        ),
      );
    }

    final selectedRunner = usableRunners
        .where((runner) => runner.folder == selectedRunnerFolder)
        .firstOrNull;
    final locationsWithRunners = RunnerLocationEnum.values.where(
      (location) => usableRunners.any((runner) => runner.location == location),
    );

    return SetupSectionWidget(
      title: l10n.runner,
      child: Row(
        children: [
          Expanded(
            child: MenuAnchor(
              menuChildren: [
                for (final location in locationsWithRunners)
                  RunnerMenuSectionWidget(
                    location: location,
                    runners: usableRunners
                        .where((runner) => runner.location == location)
                        .toList(),
                    selectedRunnerFolder: selectedRunnerFolder,
                    onRunnerSelected: onRunnerSelected,
                  ),
              ],
              builder: (context, menuController, child) {
                return OutlinedButton(
                  onPressed: () {
                    if (menuController.isOpen) {
                      menuController.close();

                      return;
                    }

                    menuController.open();
                  },
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.all(16),
                    alignment: Alignment.centerLeft,
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.wine_bar_outlined),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          selectedRunner?.version ??
                              selectedRunner?.name ??
                              l10n.choose_a_runner,
                        ),
                      ),
                      const Icon(Icons.arrow_drop_down),
                    ],
                  ),
                );
              },
            ),
          ),
          const SizedBox(width: 8),
          IconButton(
            tooltip: l10n.find_runners_again,
            onPressed: isSearching ? null : onFindRunners,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
    );
  }
}
