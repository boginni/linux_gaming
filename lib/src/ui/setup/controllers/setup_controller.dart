import 'package:feature_settings/feature_settings.dart';

import '../../../domain/dto/entities/library/game_file_entity.dart';
import '../../../domain/dto/entities/library/game_file_kind_enum.dart';
import '../../../domain/dto/entities/library/library_game_entity.dart';
import '../../../domain/dto/params/library/add_library_game_params_entity.dart';
import '../../../domain/dto/params/library/play_game_params_entity.dart';
import '../../../domain/dto/params/setup/copy_game_folder_params_entity.dart';
import '../../../domain/failures/invalid_route_params_failure.dart';
import '../../../domain/repositories/android_environment_repository.dart';
import '../../../domain/repositories/desktop_repository.dart';
import '../../../domain/repositories/game_file_repository.dart';
import '../../../domain/repositories/game_launch_repository.dart';
import '../../../domain/repositories/library_repository.dart';
import '../../../domain/repositories/runner_repository.dart';
import '../../../domain/settings/linux_gaming_settings.dart';
import 'setup_icon_controller.dart';
import 'setup_launch_options_controller.dart';
import 'setup_store.dart';
import 'setup_tab_enum.dart';

class SetupController {
  const SetupController(
    this.gameFileRepository,
    this.libraryRepository,
    this.runnerRepository,
    this.androidEnvironmentRepository,
    this.gameLaunchRepository,
    this.desktopRepository,
    this.settings, {
    required this.store,
    required this.launchOptionsController,
    required this.iconController,
    required this.path,
  });

  final GameFileRepository gameFileRepository;
  final LibraryRepository libraryRepository;
  final RunnerRepository runnerRepository;
  final AndroidEnvironmentRepository androidEnvironmentRepository;
  final GameLaunchRepository gameLaunchRepository;
  final DesktopRepository desktopRepository;
  final Settings settings;
  final SetupStore store;
  final SetupLaunchOptionsController launchOptionsController;
  final SetupIconController iconController;
  final String? path;

  Future<void> init() async {
    final hasNotReadYet = store.state is SetupStoreInitialState;

    if (hasNotReadYet) {
      await readGameFile();
    }
  }

  Future<void> readGameFile() async {
    final path = this.path;

    if (path == null || path.isEmpty) {
      final failure = InvalidRouteParamsFailure(StackTrace.current);

      store.state = SetupStoreState.failure(failure);
      failure.throwError();
    }

    store.state = SetupStoreState.loading();

    final result = await gameFileRepository.readGameFile(path);

    if (result.isFailure) {
      store.state = SetupStoreState.failure(result.failure);
      result.failure.throwError();
    }

    final gameFile = result.success;

    store.nameInLibrary.text = gameFile.name;
    store.state = SetupStoreState.success(gameFile);

    await _findGamesFolder();
    await _loadWhatWasSavedFor(gameFile);

    switch (gameFile.kind) {
      case GameFileKindEnum.windows:
        await _loadSavedRunners();
      case GameFileKindEnum.android:
        await _readApkInfo(gameFile);
        await _loadSavedAndroidEnvironments();
        await findRunningAndroidEnvironments();
    }

    await iconController.lookForIconIfSmall(gameFile);
  }

  Future<void> _loadWhatWasSavedFor(GameFileEntity gameFile) async {
    final savedGameResult = await libraryRepository.findGameByPath(
      gameFile.path,
    );

    if (savedGameResult.isFailure) {
      savedGameResult.failure.throwError();
    }

    final savedGame = savedGameResult.success;

    if (savedGame == null) {
      return;
    }

    final state = store.state;

    if (state is SetupStoreSuccessState) {
      store.state = state.copyWith(isInLibrary: true);
    }

    store.nameInLibrary.text = savedGame.name;
    store.icon = savedGame.icon;
    store.selectedRunnerFolder = savedGame.runnerFolder;
    store.selectedAndroidEnvironmentId = savedGame.androidEnvironmentId;
    launchOptionsController.showSavedOptions(savedGame.launchOptions);
  }

  Future<void> _findGamesFolder() async {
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

  Future<void> _loadSavedRunners() async {
    final runnersResult = await runnerRepository.getSavedRunners();

    if (runnersResult.isFailure) {
      runnersResult.failure.throwError();
    }

    final savedRunners = runnersResult.success;
    final state = store.state;

    if (savedRunners == null || state is! SetupStoreSuccessState) {
      return;
    }

    store.selectedRunnerFolder ??= savedRunners.recommendedRunner?.folder;
    store.state = state.copyWith(foundRunners: savedRunners);
  }

  Future<void> findRunners() async {
    final state = store.state;

    if (state is! SetupStoreSuccessState) {
      return;
    }

    store.state = state.copyWith(isSearching: true);

    final runnersResult = await runnerRepository.findRunners();

    if (runnersResult.isFailure) {
      store.state = state.copyWith(isSearching: false);
      runnersResult.failure.throwError();
    }

    final foundRunners = runnersResult.success;

    store.selectedRunnerFolder ??= foundRunners.recommendedRunner?.folder;
    store.state = state.copyWith(
      foundRunners: foundRunners,
      isSearching: false,
    );
  }

  Future<void> _readApkInfo(GameFileEntity gameFile) async {
    final apkInfoResult = await gameFileRepository.readApkInfo(gameFile);

    if (apkInfoResult.isFailure) {
      apkInfoResult.failure.throwError();
    }

    final state = store.state;

    if (state is SetupStoreSuccessState) {
      store.state = state.copyWith(apkInfo: apkInfoResult.success);
    }
  }

  Future<void> _loadSavedAndroidEnvironments() async {
    final environmentsResult = await androidEnvironmentRepository
        .getSavedEnvironments();

    if (environmentsResult.isFailure) {
      environmentsResult.failure.throwError();
    }

    final savedEnvironments = environmentsResult.success;
    final state = store.state;

    if (savedEnvironments == null || state is! SetupStoreSuccessState) {
      return;
    }

    store.selectedAndroidEnvironmentId ??= state.apkInfo
        ?.recommendedEnvironmentIn(savedEnvironments.environments)
        ?.id;
    store.state = state.copyWith(foundAndroidEnvironments: savedEnvironments);
  }

  Future<void> findAndroidEnvironments() async {
    final state = store.state;

    if (state is! SetupStoreSuccessState) {
      return;
    }

    store.state = state.copyWith(isSearching: true);

    final environmentsResult = await androidEnvironmentRepository
        .findEnvironments();

    if (environmentsResult.isFailure) {
      store.state = state.copyWith(isSearching: false);
      environmentsResult.failure.throwError();
    }

    final foundEnvironments = environmentsResult.success;

    store.selectedAndroidEnvironmentId ??= state.apkInfo
        ?.recommendedEnvironmentIn(foundEnvironments.environments)
        ?.id;
    store.state = state.copyWith(
      foundAndroidEnvironments: foundEnvironments,
      isSearching: false,
    );
    await findRunningAndroidEnvironments();
  }

  Future<void> findRunningAndroidEnvironments() async {
    final runningResult = await androidEnvironmentRepository
        .findRunningEnvironmentIds();

    if (runningResult.isFailure) {
      runningResult.failure.throwError();
    }

    final state = store.state;

    if (state is SetupStoreSuccessState) {
      store.state = state.copyWith(
        runningAndroidEnvironmentIds: runningResult.success,
      );
    }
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

  Future<void> showInFiles(String path) async {
    final showResult = await desktopRepository.showInFiles(path);

    if (showResult.isFailure) {
      showResult.failure.throwError();
    }
  }

  void selectTab(SetupTabEnum tab) {
    store.selectedTab = tab;
  }

  void selectRunner(String runnerFolder) {
    store.selectedRunnerFolder = runnerFolder;
  }

  void selectAndroidEnvironment(String environmentId) {
    store.selectedAndroidEnvironmentId = environmentId;
  }

  Future<LibraryGameEntity?> addToLibrary() async {
    final state = store.state;

    if (state is! SetupStoreSuccessState) {
      return null;
    }

    final gameFile = state.gameFile;
    final typedName = store.nameInLibrary.text.trim();
    final nameInLibrary = typedName.isEmpty ? gameFile.name : typedName;
    final gamesFolder = store.gamesFolder;
    final canCopyToGamesFolder =
        store.copiesToGamesFolder && gamesFolder != null;
    var gameFilePath = gameFile.path;

    store.state = state.copyWith(isWorking: true);

    if (canCopyToGamesFolder) {
      final copyResult = await gameFileRepository.copyGameFolder(
        CopyGameFolderParamsEntity(
          gameFilePath: gameFile.path,
          gamesFolder: gamesFolder,
        ),
        onProgress: (copyProgress) {
          store.state = state.copyWith(
            isWorking: true,
            copyProgress: copyProgress,
          );
        },
      );

      if (copyResult.isFailure) {
        store.state = state.copyWith(
          isWorking: false,
          actionFailure: copyResult.failure,
        );
        copyResult.failure.throwError();
      }

      gameFilePath = copyResult.success;
    }

    final addResult = await libraryRepository.addGame(
      AddLibraryGameParamsEntity(
        path: gameFilePath,
        name: nameInLibrary,
        kind: gameFile.kind,
        replacedPath: gameFile.path,
        runnerFolder: store.selectedRunnerFolder,
        androidEnvironmentId: store.selectedAndroidEnvironmentId,
        androidPackageName: state.apkInfo?.packageName,
        icon: store.icon,
        launchOptions: launchOptionsController.chosenLaunchOptions,
      ),
    );

    if (addResult.isFailure) {
      store.state = state.copyWith(
        isWorking: false,
        actionFailure: addResult.failure,
      );
      addResult.failure.throwError();
    }

    store.state = state.copyWith(isWorking: false);

    return addResult.success;
  }

  Future<bool> justPlay() async {
    final state = store.state;

    if (state is! SetupStoreSuccessState) {
      return false;
    }

    final gameFile = state.gameFile;

    return _playGame(
      PlayGameParamsEntity(
        gameId: gameFile.id,
        path: gameFile.path,
        kind: gameFile.kind,
        runnerFolder: store.selectedRunnerFolder,
        androidEnvironmentId: store.selectedAndroidEnvironmentId,
        androidPackageName: state.apkInfo?.packageName,
        launchOptions: launchOptionsController.chosenLaunchOptions,
      ),
    );
  }

  Future<bool> addAndPlay() async {
    final addedGame = await addToLibrary();

    if (addedGame == null) {
      return false;
    }

    return _playGame(addedGame.playParams);
  }

  Future<bool> _playGame(PlayGameParamsEntity playParams) async {
    final state = store.state;

    if (state is! SetupStoreSuccessState) {
      return false;
    }

    store.state = state.copyWith(isWorking: true);

    final playResult = await gameLaunchRepository.play(playParams);

    if (playResult.isFailure) {
      store.state = state.copyWith(
        isWorking: false,
        actionFailure: playResult.failure,
      );
      playResult.failure.throwError();
    }

    store.state = state.copyWith(isWorking: false);

    return true;
  }
}
