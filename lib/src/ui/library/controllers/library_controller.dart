import '../../../domain/dto/entities/library/game_file_entity.dart';
import '../../../domain/dto/entities/library/library_game_entity.dart';
import '../../../domain/repositories/desktop_repository.dart';
import '../../../domain/repositories/game_file_repository.dart';
import '../../../domain/repositories/game_launch_repository.dart';
import '../../../domain/repositories/library_repository.dart';
import 'library_store.dart';

class LibraryController {
  const LibraryController(
    this.libraryRepository,
    this.gameFileRepository,
    this.gameLaunchRepository,
    this.desktopRepository, {
    required this.store,
  });

  final LibraryRepository libraryRepository;
  final GameFileRepository gameFileRepository;
  final GameLaunchRepository gameLaunchRepository;
  final DesktopRepository desktopRepository;
  final LibraryStore store;

  Future<void> init() async {
    final hasNotLoadedYet = store.state is LibraryStoreInitialState;

    if (hasNotLoadedYet) {
      watchRunningGames();
      await loadGames();
    }
  }

  void watchRunningGames() {
    store.runningGameIds = gameLaunchRepository.runningGameIds;
    store.runningGamesSubscription ??= gameLaunchRepository
        .watchRunningGameIds()
        .listen((runningGameIds) {
          store.runningGameIds = runningGameIds;
        });
  }

  Future<void> loadGames() async {
    store.state = LibraryStoreState.loading();

    final result = await libraryRepository.getGames();

    if (result.isFailure) {
      store.state = LibraryStoreState.failure(result.failure);
      result.failure.throwError();
    }

    final games = result.success;

    if (games.isEmpty) {
      store.state = LibraryStoreState.empty();

      return;
    }

    store.state = LibraryStoreState.success(games);
  }

  Future<GameFileEntity?> pickGameFile({required String typeLabel}) async {
    final result = await gameFileRepository.pickGameFile(typeLabel: typeLabel);

    if (result.isFailure) {
      result.failure.throwError();
    }

    return result.success;
  }

  Future<void> play(LibraryGameEntity game) async {
    final playResult = await gameLaunchRepository.play(game.playParams);

    if (playResult.isFailure) {
      playResult.failure.throwError();
    }
  }

  Future<void> showInFiles(String path) async {
    final showResult = await desktopRepository.showInFiles(path);

    if (showResult.isFailure) {
      showResult.failure.throwError();
    }
  }

  Future<void> removeGame(LibraryGameEntity game) async {
    final removeResult = await libraryRepository.removeGame(game.id);

    if (removeResult.isFailure) {
      removeResult.failure.throwError();
    }

    await loadGames();
  }
}
