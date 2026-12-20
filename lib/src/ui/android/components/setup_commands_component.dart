import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

import '../../../domain/dto/entities/android/setup_command_entity.dart';
import 'setup_command_tile.dart';

class SetupCommandsComponent extends StatelessWidget {
  const SetupCommandsComponent({
    super.key,
    required this.commands,
    required this.onCopyCommand,
    required this.onOpenLink,
  });

  final List<SetupCommandEntity> commands;
  final ValueChanged<String> onCopyCommand;
  final ValueChanged<String> onOpenLink;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final textTheme = Theme.of(context).textTheme;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(l10n.run_these_in_a_terminal, style: textTheme.labelLarge),
          const SizedBox(height: 8),

          for (final command in commands)
            SetupCommandTile(
              stepNumber: commands.indexOf(command) + 1,
              command: command,
              onCopy: () => onCopyCommand(command.command),
              onOpenLink: () => onOpenLink(command.command),
            ),
        ],
      ),
    );
  }
}
