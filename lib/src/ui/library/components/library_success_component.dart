import 'package:flutter/material.dart';

import '../../../domain/dto/entities/library/library_game_entity.dart';
import 'library_game_card.dart';

class LibrarySuccessComponent extends StatelessWidget {
  const LibrarySuccessComponent({
    super.key,
    required this.games,
    required this.runningGameIds,
    required this.onPlay,
    required this.onSetUp,
    required this.onRemove,
    required this.onShowInFiles,
  });

  final List<LibraryGameEntity> games;
  final Set<String> runningGameIds;
  final ValueChanged<LibraryGameEntity> onPlay;
  final ValueChanged<LibraryGameEntity> onSetUp;
  final ValueChanged<LibraryGameEntity> onRemove;
  final ValueChanged<String> onShowInFiles;

  @override
  Widget build(BuildContext context) {
    return GridView.extent(
      padding: const EdgeInsets.all(16),
      maxCrossAxisExtent: 220,
      childAspectRatio: 0.72,
      mainAxisSpacing: 12,
      crossAxisSpacing: 12,
      children: [
        for (final game in games)
          LibraryGameCard(
            game: game,
            isRunning: runningGameIds.contains(game.id),
            onPlay: () => onPlay(game),
            onSetUp: () => onSetUp(game),
            onRemove: () => onRemove(game),
            onShowInFiles: onShowInFiles,
          ),
      ],
    );
  }
}
