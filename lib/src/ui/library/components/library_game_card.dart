import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

import '../../../domain/dto/entities/library/game_file_kind_enum.dart';
import '../../../domain/dto/entities/library/library_game_entity.dart';
import 'library_game_action_button.dart';
import 'library_game_menu.dart';

class LibraryGameCard extends StatelessWidget {
  const LibraryGameCard({
    super.key,
    required this.game,
    required this.isRunning,
    required this.onPlay,
    required this.onSetUp,
    required this.onRemove,
    required this.onShowInFiles,
  });

  final LibraryGameEntity game;
  final bool isRunning;
  final VoidCallback onPlay;
  final VoidCallback onSetUp;
  final VoidCallback onRemove;
  final ValueChanged<String> onShowInFiles;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final icon = game.icon;
    final prefixFolder = game.prefixFolder;
    final kindIcon = switch (game.kind) {
      GameFileKindEnum.windows => Icons.desktop_windows_outlined,
      GameFileKindEnum.android => Icons.android,
    };

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onSetUp,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: ColoredBox(
                color: colorScheme.primaryContainer,
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: icon == null
                      ? Icon(
                          kindIcon,
                          size: 56,
                          color: colorScheme.onPrimaryContainer,
                        )
                      : Image.memory(
                          icon,
                          fit: BoxFit.contain,
                          filterQuality: FilterQuality.medium,
                        ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 8, 4, 0),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      game.name,
                      style: theme.textTheme.titleSmall,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  LibraryGameMenu(
                    tooltip: context.l10n.set_up_again,
                    onSetUp: onSetUp,
                    onRemove: onRemove,
                    onShowGameInFiles: () => onShowInFiles(game.path),
                    onShowPrefixInFiles: prefixFolder == null
                        ? null
                        : () => onShowInFiles(prefixFolder),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
              child: LibraryGameActionButton(
                isRunning: isRunning,
                onPlay: onPlay,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
