import 'package:app_l10n/app_l10n.dart';
import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:flutter/material.dart';

import '../../../domain/dto/entities/library/copy_progress_entity.dart';
import '../../../domain/failures/game_folder_already_exists_failure.dart';
import '../../../domain/failures/launch_tool_missing_failure.dart';

class SetupActionsFooterComponent extends StatelessWidget {
  const SetupActionsFooterComponent({
    super.key,
    required this.isWorking,
    required this.canPlay,
    required this.isInLibrary,
    required this.copyProgress,
    required this.actionFailure,
    required this.onAddToLibrary,
    required this.onJustPlay,
    required this.onAddAndPlay,
  });

  final bool isWorking;
  final bool canPlay;
  final bool isInLibrary;
  final CopyProgressEntity? copyProgress;
  final Failure? actionFailure;
  final VoidCallback onAddToLibrary;
  final VoidCallback onJustPlay;
  final VoidCallback onAddAndPlay;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colorScheme = Theme.of(context).colorScheme;
    final copyProgress = this.copyProgress;
    final isCopying = isWorking && copyProgress != null;
    final isStarting = isWorking && copyProgress == null;
    final canStartGame = canPlay && isWorking == false;
    final failureText = switch (actionFailure) {
      null => null,
      GameFolderAlreadyExistsFailure(:final path) =>
        l10n.x_is_already_in_games_folder(path),
      LaunchToolMissingFailure(:final toolName) => l10n.x_is_not_installed(
        toolName,
      ),
      _ => l10n.could_not_finish_this,
    };

    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (isCopying) LinearProgressIndicator(value: copyProgress.share),
          if (isCopying)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(
                l10n.copying_x_percent('${(copyProgress.share * 100).floor()}'),
              ),
            ),
          if (isStarting) const LinearProgressIndicator(),
          if (failureText != null)
            Text(failureText, style: TextStyle(color: colorScheme.error)),
          const SizedBox(height: 16),
          Wrap(
            alignment: WrapAlignment.end,
            spacing: 12,
            runSpacing: 12,
            children: [
              if (isInLibrary)
                OutlinedButton.icon(
                  onPressed: isWorking ? null : onAddToLibrary,
                  icon: const Icon(Icons.save_outlined),
                  label: Text(l10n.save_changes),
                ),
              if (isInLibrary)
                FilledButton.icon(
                  onPressed: canStartGame ? onAddAndPlay : null,
                  icon: const Icon(Icons.play_arrow_rounded),
                  label: Text(l10n.play),
                ),
              if (isInLibrary == false)
                OutlinedButton.icon(
                  onPressed: isWorking ? null : onAddToLibrary,
                  icon: const Icon(Icons.library_add_outlined),
                  label: Text(l10n.add_to_library),
                ),
              if (isInLibrary == false)
                FilledButton.tonalIcon(
                  onPressed: canStartGame ? onJustPlay : null,
                  icon: const Icon(Icons.play_arrow_outlined),
                  label: Text(l10n.just_play),
                ),
              if (isInLibrary == false)
                FilledButton.icon(
                  onPressed: canStartGame ? onAddAndPlay : null,
                  icon: const Icon(Icons.play_arrow_rounded),
                  label: Text(l10n.add_and_play),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
