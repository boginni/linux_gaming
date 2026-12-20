import 'dart:typed_data';

import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

import '../../../domain/dto/entities/library/game_file_entity.dart';
import '../../../domain/dto/entities/library/game_file_kind_enum.dart';
import '../../app/extensions/byte_count_extension.dart';

class SetupHeaderComponent extends StatelessWidget {
  const SetupHeaderComponent({
    super.key,
    required this.gameFile,
    required this.icon,
    required this.nameInLibrary,
    required this.isLookingForIcon,
    required this.onLookForIcon,
    required this.onChooseIcon,
  });

  final GameFileEntity gameFile;
  final Uint8List? icon;
  final TextEditingController nameInLibrary;
  final bool isLookingForIcon;
  final VoidCallback onLookForIcon;
  final VoidCallback onChooseIcon;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final icon = this.icon;
    final kindIcon = switch (gameFile.kind) {
      GameFileKindEnum.windows => Icons.desktop_windows_outlined,
      GameFileKindEnum.android => Icons.android,
    };

    final kindLabel = switch (gameFile.kind) {
      GameFileKindEnum.windows => l10n.windows_game,
      GameFileKindEnum.android => l10n.android_app,
    };

    return Row(
      children: [
        Stack(
          alignment: Alignment.center,
          children: [
            Ink(
              width: 72,
              height: 72,
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: colorScheme.primaryContainer,
                borderRadius: BorderRadius.circular(16),
              ),
              child: icon == null
                  ? Icon(
                      kindIcon,
                      size: 36,
                      color: colorScheme.onPrimaryContainer,
                    )
                  : Image.memory(
                      icon,
                      fit: BoxFit.contain,
                      filterQuality: FilterQuality.medium,
                    ),
            ),
            if (isLookingForIcon) const CircularProgressIndicator(),
          ],
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextField(
                controller: nameInLibrary,
                style: theme.textTheme.titleLarge,
                decoration: InputDecoration(
                  labelText: l10n.name_in_library,
                  isDense: true,
                ),
              ),
              const SizedBox(height: 6),
              Row(
                children: [
                  Icon(kindIcon, size: 16, color: colorScheme.primary),
                  const SizedBox(width: 6),
                  Text(
                    '$kindLabel · ${gameFile.byteCount.readableByteCount}',
                    style: theme.textTheme.labelLarge,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      gameFile.path,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
              Row(
                children: [
                  TextButton.icon(
                    onPressed: isLookingForIcon ? null : onLookForIcon,
                    icon: const Icon(Icons.image_search_outlined, size: 18),
                    label: Text(
                      isLookingForIcon
                          ? l10n.looking_for_its_icon
                          : l10n.look_for_its_icon_in_the_file,
                    ),
                  ),
                  TextButton.icon(
                    onPressed: onChooseIcon,
                    icon: const Icon(Icons.image_outlined, size: 18),
                    label: Text(l10n.choose_image),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}
