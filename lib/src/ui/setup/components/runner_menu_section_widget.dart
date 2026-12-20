import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

import '../../../domain/dto/entities/runners/runner_entity.dart';
import '../../../domain/dto/entities/runners/runner_kind_enum.dart';
import '../../../domain/dto/entities/runners/runner_location_enum.dart';

class RunnerMenuSectionWidget extends StatelessWidget {
  const RunnerMenuSectionWidget({
    super.key,
    required this.location,
    required this.runners,
    required this.selectedRunnerFolder,
    required this.onRunnerSelected,
  });

  final RunnerLocationEnum location;
  final List<RunnerEntity> runners;
  final String? selectedRunnerFolder;
  final ValueChanged<String> onRunnerSelected;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final locationLabel = switch (location) {
      RunnerLocationEnum.appFolder => l10n.in_the_app_folder,
      RunnerLocationEnum.steam => l10n.from_steam,
      RunnerLocationEnum.system => l10n.installed_on_the_system,
    };

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
          child: Text(
            locationLabel.toUpperCase(),
            style: theme.textTheme.labelSmall?.copyWith(
              color: theme.colorScheme.primary,
              letterSpacing: 1.2,
            ),
          ),
        ),

        for (final runner in runners)
          MenuItemButton(
            onPressed: () => onRunnerSelected(runner.folder),
            leadingIcon: Icon(
              runner.folder == selectedRunnerFolder
                  ? Icons.check
                  : Icons.wine_bar_outlined,
            ),
            trailingIcon: Text(
              switch (runner.kind) {
                RunnerKindEnum.proton => l10n.proton,
                RunnerKindEnum.wine => l10n.wine,
              },
              style: theme.textTheme.labelSmall,
            ),
            child: Text(runner.version ?? runner.name),
          ),
      ],
    );
  }
}
