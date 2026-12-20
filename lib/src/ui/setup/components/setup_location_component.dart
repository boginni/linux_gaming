import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

import '../../../domain/dto/entities/library/game_folder_summary_entity.dart';
import '../../app/extensions/byte_count_extension.dart';
import '../../app/components/folder_path_widget.dart';
import 'setup_section_widget.dart';

class SetupLocationComponent extends StatelessWidget {
  const SetupLocationComponent({
    super.key,
    required this.gameFolder,
    required this.gamesFolder,
    required this.folderSummary,
    required this.copiesToGamesFolder,
    required this.onCopiesToGamesFolderChanged,
    required this.onChangeGamesFolder,
    required this.onShowInFiles,
  });

  final String gameFolder;
  final String? gamesFolder;
  final GameFolderSummaryEntity? folderSummary;
  final bool copiesToGamesFolder;
  final ValueChanged<bool> onCopiesToGamesFolderChanged;
  final VoidCallback onChangeGamesFolder;
  final ValueChanged<String> onShowInFiles;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final folderSummary = this.folderSummary;
    final gamesFolder = this.gamesFolder;
    final copyDescription = folderSummary == null
        ? l10n.measuring_the_game_folder
        : l10n.copies_x_files_y_into_z(
            '${folderSummary.fileCount}',
            folderSummary.byteCount.readableByteCount,
            gamesFolder ?? '',
          );

    return SetupSectionWidget(
      title: l10n.where_the_game_lives,
      child: Card(
        margin: EdgeInsets.zero,
        clipBehavior: Clip.antiAlias,
        child: RadioGroup<bool>(
          groupValue: copiesToGamesFolder,
          onChanged: (shouldCopyToGamesFolder) {
            onCopiesToGamesFolderChanged(shouldCopyToGamesFolder ?? false);
          },
          child: Column(
            children: [
              RadioListTile<bool>(
                value: false,
                title: Text(l10n.keep_it_where_it_is),
                subtitle: FolderPathWidget(
                  path: gameFolder,
                  onShowInFiles: () => onShowInFiles(gameFolder),
                ),
              ),
              RadioListTile<bool>(
                value: true,
                title: Text(l10n.copy_to_games_folder),
                subtitle: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (copiesToGamesFolder) Text(copyDescription),
                    if (gamesFolder != null)
                      FolderPathWidget(
                        path: gamesFolder,
                        onShowInFiles: () => onShowInFiles(gamesFolder),
                      ),
                  ],
                ),
                secondary: TextButton(
                  onPressed: onChangeGamesFolder,
                  child: Text(l10n.change_folder),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
