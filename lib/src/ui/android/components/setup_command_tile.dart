import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

import '../../../domain/dto/entities/android/setup_command_entity.dart';
import '../../../domain/dto/entities/android/setup_step_enum.dart';

class SetupCommandTile extends StatelessWidget {
  const SetupCommandTile({
    super.key,
    required this.stepNumber,
    required this.command,
    required this.onCopy,
    required this.onOpenLink,
  });

  final int stepNumber;
  final SetupCommandEntity command;
  final VoidCallback onCopy;
  final VoidCallback onOpenLink;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final stepDescription = switch (command.step) {
      SetupStepEnum.readTheGuide => l10n.read_the_official_guide,
      SetupStepEnum.addWaydroidRepository => l10n.add_waydroid_repository,
      SetupStepEnum.installWaydroid => l10n.install_waydroid,
      SetupStepEnum.initializeWaydroid =>
        l10n.download_android_into_waydroid_with_google_apps,
      SetupStepEnum.startWaydroidService => l10n.start_waydroid_now_and_at_boot,
      SetupStepEnum.installAndroidStudio => l10n.install_android_studio,
      SetupStepEnum.downloadSystemImage => l10n.download_an_android_image,
      SetupStepEnum.createVirtualDevice => l10n.create_a_virtual_device,
    };

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text('$stepNumber. ', style: theme.textTheme.titleSmall),
              Expanded(child: Text(stepDescription)),
              if (command.needsRoot)
                Chip(
                  avatar: const Icon(Icons.admin_panel_settings_outlined),
                  label: Text(l10n.needs_root),
                  visualDensity: VisualDensity.compact,
                ),
            ],
          ),
          const SizedBox(height: 4),
          Container(
            padding: const EdgeInsets.only(left: 12),
            decoration: BoxDecoration(
              color: colorScheme.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              children: [
                Expanded(
                  child: SelectableText(
                    command.command,
                    style: theme.textTheme.bodySmall?.copyWith(
                      fontFamily: 'monospace',
                    ),
                  ),
                ),
                if (command.isLink)
                  IconButton(
                    tooltip: l10n.open_link,
                    onPressed: onOpenLink,
                    icon: const Icon(Icons.open_in_new),
                  ),
                IconButton(
                  tooltip: l10n.copy_command,
                  onPressed: onCopy,
                  icon: const Icon(Icons.copy),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
