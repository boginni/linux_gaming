import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

import 'setup_launch_command_preview_widget.dart';
import 'setup_section_widget.dart';

class SetupAdvancedTabComponent extends StatelessWidget {
  const SetupAdvancedTabComponent({
    super.key,
    required this.launchArguments,
    required this.environmentVariableLines,
    required this.launchCommandPreview,
    required this.onLaunchOptionsTyped,
    required this.onCopyLaunchCommand,
  });

  final TextEditingController launchArguments;
  final TextEditingController environmentVariableLines;
  final TextEditingController launchCommandPreview;
  final ValueChanged<String> onLaunchOptionsTyped;
  final VoidCallback onCopyLaunchCommand;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SetupSectionWidget(
          title: l10n.launch_arguments,
          child: TextField(
            controller: launchArguments,
            onChanged: onLaunchOptionsTyped,
            decoration: InputDecoration(
              helperText: l10n.like_steams_launch_options,
              hintText: '-windowed -nointro',
              border: const OutlineInputBorder(),
            ),
          ),
        ),
        SetupSectionWidget(
          title: l10n.environment_variables,
          child: TextField(
            controller: environmentVariableLines,
            onChanged: onLaunchOptionsTyped,
            minLines: 5,
            maxLines: 5,
            style: const TextStyle(fontFamily: 'monospace'),
            decoration: InputDecoration(
              helperText: l10n.one_name_value_per_line,
              hintText: 'DXVK_HUD=fps\nPROTON_ENABLE_NVAPI=1',
              border: const OutlineInputBorder(),
            ),
          ),
        ),
        SetupSectionWidget(
          title: l10n.command_that_runs_the_game,
          child: SetupLaunchCommandPreviewWidget(
            launchCommandPreview: launchCommandPreview,
            onCopyLaunchCommand: onCopyLaunchCommand,
          ),
        ),
      ],
    );
  }
}
