import 'package:feature_settings/feature_settings.dart';

import '../../../domain/repositories/game_file_repository.dart';
import '../../../domain/settings/linux_gaming_settings.dart';
import 'setup_store.dart';

class SetupGamesFolderController {
  const SetupGamesFolderController(
    this.gameFileRepository,
    this.settings, {
    required this.store,
  });

  final GameFileRepository gameFileRepository;
  final Settings settings;
  final SetupStore store;

  Future<void> findGamesFolder() async {
    final chosenGamesFolder = settings.get(LinuxGamingSettings.gamesFolder);

    if (chosenGamesFolder != null) {
      store.gamesFolder = chosenGamesFolder;

      return;
    }

    final defaultFolderResult = await gameFileRepository
        .findDefaultGamesFolder();

    if (defaultFolderResult.isFailure) {
      defaultFolderResult.failure.throwError();
    }

    store.gamesFolder = defaultFolderResult.success;
  }

  Future<void> chooseToCopyToGamesFolder(bool shouldCopyToGamesFolder) async {
    store.copiesToGamesFolder = shouldCopyToGamesFolder;

    final state = store.state;
    final needsFolderSummary =
        shouldCopyToGamesFolder &&
        state is SetupStoreSuccessState &&
        state.folderSummary == null;

    if (needsFolderSummary) {
      final summaryResult = await gameFileRepository.measureGameFolder(
        state.gameFile.folder,
      );

      if (summaryResult.isFailure) {
        summaryResult.failure.throwError();
      }

      final measuredState = store.state;

      if (measuredState is SetupStoreSuccessState) {
        store.state = measuredState.copyWith(
          folderSummary: summaryResult.success,
        );
      }
    }
  }

  Future<void> changeGamesFolder() async {
    final folderResult = await gameFileRepository.pickGamesFolder();

    if (folderResult.isFailure) {
      folderResult.failure.throwError();
    }

    final pickedFolder = folderResult.success;

    if (pickedFolder != null) {
      settings.set(LinuxGamingSettings.gamesFolder, pickedFolder);
      store.gamesFolder = pickedFolder;
    }
  }
}
