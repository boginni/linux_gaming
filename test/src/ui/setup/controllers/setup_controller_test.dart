import 'dart:typed_data';

import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:feature_settings/feature_settings.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:linux_gaming/src/domain/dto/entities/library/copy_progress_entity.dart';
import 'package:linux_gaming/src/domain/dto/entities/library/game_file_entity.dart';
import 'package:linux_gaming/src/domain/dto/entities/library/game_file_kind_enum.dart';
import 'package:linux_gaming/src/domain/dto/entities/library/game_launch_options_entity.dart';
import 'package:linux_gaming/src/domain/dto/entities/library/library_game_entity.dart';
import 'package:linux_gaming/src/domain/dto/entities/library/window_mode_enum.dart';
import 'package:linux_gaming/src/domain/dto/entities/runners/found_runners_entity.dart';
import 'package:linux_gaming/src/domain/dto/entities/runners/runner_entity.dart';
import 'package:linux_gaming/src/domain/dto/entities/runners/runner_kind_enum.dart';
import 'package:linux_gaming/src/domain/dto/entities/runners/runner_location_enum.dart';
import 'package:linux_gaming/src/domain/dto/params/library/add_library_game_params_entity.dart';
import 'package:linux_gaming/src/domain/dto/params/setup/copy_game_folder_params_entity.dart';
import 'package:linux_gaming/src/domain/failures/invalid_route_params_failure.dart';
import 'package:linux_gaming/src/domain/dto/entities/android/android_environment_entity.dart';
import 'package:linux_gaming/src/domain/dto/entities/android/android_environment_kind_enum.dart';
import 'package:linux_gaming/src/domain/dto/entities/android/apk_info_entity.dart';
import 'package:linux_gaming/src/domain/dto/entities/android/found_android_environments_entity.dart';
import 'package:linux_gaming/src/domain/dto/params/library/play_game_params_entity.dart';
import 'package:linux_gaming/src/domain/repositories/android_environment_repository.dart';
import 'package:linux_gaming/src/domain/repositories/desktop_repository.dart';
import 'package:linux_gaming/src/domain/repositories/game_file_repository.dart';
import 'package:linux_gaming/src/domain/repositories/game_launch_repository.dart';
import 'package:linux_gaming/src/domain/repositories/library_repository.dart';
import 'package:linux_gaming/src/domain/repositories/runner_repository.dart';
import 'package:linux_gaming/src/domain/settings/linux_gaming_settings.dart';
import 'package:linux_gaming/src/ui/setup/controllers/setup_controller.dart';
import 'package:linux_gaming/src/ui/setup/controllers/setup_icon_controller.dart';
import 'package:linux_gaming/src/ui/setup/controllers/setup_games_folder_controller.dart';
import 'package:linux_gaming/src/ui/setup/controllers/setup_launch_command_controller.dart';
import 'package:linux_gaming/src/ui/setup/controllers/setup_launch_options_controller.dart';
import 'package:linux_gaming/src/ui/setup/controllers/setup_store.dart';
import 'package:mocktail/mocktail.dart';

class MockGameFileRepository extends Mock implements GameFileRepository {}

class MockLibraryRepository extends Mock implements LibraryRepository {}

class MockRunnerRepository extends Mock implements RunnerRepository {}

class MockSettings extends Mock implements Settings {}

class MockAndroidEnvironmentRepository extends Mock
    implements AndroidEnvironmentRepository {}

class MockGameLaunchRepository extends Mock implements GameLaunchRepository {}

class MockDesktopRepository extends Mock implements DesktopRepository {}

void main() {
  const gameFile = GameFileEntity(
    id: 'game-1',
    path: '/downloads/Hollow/Game.exe',
    name: 'Game',
    folder: '/downloads/Hollow',
    kind: GameFileKindEnum.windows,
  );
  const protonRunner = RunnerEntity(
    name: 'GE-Proton11-18',
    folder: '/runners/GE-Proton11-18',
    kind: RunnerKindEnum.proton,
    location: RunnerLocationEnum.steam,
  );

  late MockGameFileRepository gameFileRepository;
  late MockLibraryRepository libraryRepository;
  late MockRunnerRepository runnerRepository;
  late MockSettings settings;
  late MockAndroidEnvironmentRepository androidEnvironmentRepository;
  late MockGameLaunchRepository gameLaunchRepository;
  late SetupStore store;

  setUpAll(() {
    registerFallbackValue(
      const AddLibraryGameParamsEntity(
        path: '',
        name: '',
        kind: GameFileKindEnum.windows,
      ),
    );
    registerFallbackValue(
      const CopyGameFolderParamsEntity(gameFilePath: '', gamesFolder: ''),
    );
    registerFallbackValue(
      const PlayGameParamsEntity(
        gameId: '',
        path: '',
        kind: GameFileKindEnum.windows,
      ),
    );
  });

  setUp(() {
    gameFileRepository = MockGameFileRepository();
    libraryRepository = MockLibraryRepository();
    runnerRepository = MockRunnerRepository();
    settings = MockSettings();
    androidEnvironmentRepository = MockAndroidEnvironmentRepository();
    gameLaunchRepository = MockGameLaunchRepository();
    store = SetupStore();

    when(
      () => gameFileRepository.readGameFile(gameFile.path),
    ).thenAnswer((_) async => const Result.success(gameFile));
    when(
      () => gameFileRepository.extractIcon(gameFile),
    ).thenAnswer((_) async => const Result.success(null));
    when(
      () => gameFileRepository.findDefaultGamesFolder(),
    ).thenAnswer((_) async => const Result.success('/home/me/Games'));
    when(() => settings.get(LinuxGamingSettings.gamesFolder)).thenReturn(null);
    when(
      () => gameLaunchRepository.play(any()),
    ).thenAnswer((_) async => const Result.success());
    when(() => runnerRepository.getSavedRunners()).thenAnswer(
      (_) async => const Result.success(
        FoundRunnersEntity(
          runners: [protonRunner],
          umuLauncherVersion: '1.4.4',
        ),
      ),
    );
    when(
      () => libraryRepository.findGameByPath(any()),
    ).thenAnswer((_) async => const Result.success(null));
    when(() => libraryRepository.addGame(any())).thenAnswer(
      (call) async {
        final params =
            call.positionalArguments.single as AddLibraryGameParamsEntity;

        return Result.success(
          LibraryGameEntity(
            id: 'game-1',
            path: params.path,
            name: params.name,
            kind: params.kind,
            addedAt: DateTime(2026),
          ),
        );
      },
    );
  });

  SetupController controllerFor(String? path) {
    final launchOptionsController = SetupLaunchOptionsController(store: store);

    return SetupController(
      gameFileRepository,
      libraryRepository,
      runnerRepository,
      androidEnvironmentRepository,
      gameLaunchRepository,
      MockDesktopRepository(),
      store: store,
      launchOptionsController: launchOptionsController,
      iconController: SetupIconController(gameFileRepository, store: store),
      gamesFolderController: SetupGamesFolderController(
        gameFileRepository,
        settings,
        store: store,
      ),
      launchCommandController: SetupLaunchCommandController(
        gameLaunchRepository,
        MockDesktopRepository(),
        store: store,
        launchOptionsController: launchOptionsController,
      ),
      path: path,
    );
  }

  AddLibraryGameParamsEntity addedParams() =>
      verify(() => libraryRepository.addGame(captureAny())).captured.single
          as AddLibraryGameParamsEntity;

  test('given no path when the page opens then it fails as invalid', () async {
    await expectLater(
      controllerFor(null).init(),
      throwsA(isA<InvalidRouteParamsFailure>()),
    );

    expect(
      (store.state as SetupStoreFailureState).failure,
      isA<InvalidRouteParamsFailure>(),
    );
  });

  test(
    'given an .exe when the page opens then its name, games folder and runner are filled in',
    () async {
      await controllerFor(gameFile.path).init();

      expect(store.state, isA<SetupStoreSuccessState>());
      expect(store.nameInLibrary.text, 'Game');
      expect(store.gamesFolder, '/home/me/Games');
      expect(store.selectedRunnerFolder, protonRunner.folder);
      expect(store.copiesToGamesFolder, isFalse);
      expect((store.state as SetupStoreSuccessState).isInLibrary, isFalse);
    },
  );

  test(
    'given a typed name when adding to the library then that name and runner are saved',
    () async {
      final controller = controllerFor(gameFile.path);

      await controller.init();
      store.nameInLibrary.text = '  Hollow  ';

      final addedGame = await controller.addToLibrary();
      final savedParams = addedParams();

      expect(addedGame?.name, 'Hollow');
      expect(savedParams.name, 'Hollow');
      expect(savedParams.path, gameFile.path);
      expect(savedParams.runnerFolder, protonRunner.folder);
      verifyNever(
        () => gameFileRepository.copyGameFolder(
          any(),
          onProgress: any(named: 'onProgress'),
        ),
      );
    },
  );

  test(
    'given a fixed-size window and extras are chosen when adding then they are saved with the game',
    () async {
      final controller = controllerFor(gameFile.path);

      await controller.init();
      controller.launchOptionsController
        ..chooseWindowMode(WindowModeEnum.wineVirtualDesktop)
        ..chooseWindowSize(width: 1280, height: 720)
        ..chooseToUseGameMode(true);
      store.launchArguments.text = ' -windowed ';
      store.environmentVariableLines.text = 'DXVK_HUD=fps';

      await controller.addToLibrary();

      final savedOptions = addedParams().launchOptions;

      expect(savedOptions.windowMode, WindowModeEnum.wineVirtualDesktop);
      expect(savedOptions.windowWidth, 1280);
      expect(savedOptions.windowHeight, 720);
      expect(savedOptions.usesGameMode, isTrue);
      expect(savedOptions.usesMangoHud, isFalse);
      expect(savedOptions.launchArguments, '-windowed');
      expect(savedOptions.environmentVariableLines, 'DXVK_HUD=fps');
    },
  );

  test(
    'given the game is already in the library when the page opens then its saved choices are shown',
    () async {
      when(() => libraryRepository.findGameByPath(gameFile.path)).thenAnswer(
        (_) async => Result.success(
          LibraryGameEntity(
            id: 'game-1',
            path: gameFile.path,
            name: 'Hollow Knight',
            kind: GameFileKindEnum.windows,
            addedAt: DateTime(2026),
            runnerFolder: '/runners/wine',
            launchOptions: const GameLaunchOptionsEntity(
              windowMode: WindowModeEnum.gamescope,
              windowWidth: 2560,
              windowHeight: 1440,
              usesMangoHud: true,
              launchArguments: '-nointro',
            ),
          ),
        ),
      );

      await controllerFor(gameFile.path).init();

      expect((store.state as SetupStoreSuccessState).isInLibrary, isTrue);
      expect(store.nameInLibrary.text, 'Hollow Knight');
      expect(store.selectedRunnerFolder, '/runners/wine');
      expect(store.windowMode, WindowModeEnum.gamescope);
      expect(store.windowWidth.text, '2560');
      expect(store.windowHeight.text, '1440');
      expect(store.usesMangoHud, isTrue);
      expect(store.launchArguments.text, '-nointro');
    },
  );

  test(
    'given copying to the games folder is chosen when adding then the copy is what is saved',
    () async {
      final controller = controllerFor(gameFile.path);
      const copiedGameFile = GameFileEntity(
        id: 'game-1',
        path: '/home/me/Games/Hollow/Game.exe',
        name: 'Game',
        folder: '/home/me/Games/Hollow',
        kind: GameFileKindEnum.windows,
      );

      when(
        () => gameFileRepository.copyGameFolder(
          any(),
          onProgress: any(named: 'onProgress'),
        ),
      ).thenAnswer((call) async {
        final onProgress =
            call.namedArguments[#onProgress]
                as void Function(CopyProgressEntity progress);

        onProgress(const CopyProgressEntity(copiedBytes: 5, totalBytes: 10));

        return const Result.success('/home/me/Games/Hollow/Game.exe');
      });
      when(
        () => gameFileRepository.readGameFile('/home/me/Games/Hollow/Game.exe'),
      ).thenAnswer((_) async => const Result.success(copiedGameFile));

      when(
        () => gameFileRepository.extractIcon(copiedGameFile),
      ).thenAnswer((_) async => const Result.success(null));

      await controller.init();
      store.copiesToGamesFolder = true;

      await controller.addToLibrary();

      final savedParams = addedParams();

      expect(savedParams.path, '/home/me/Games/Hollow/Game.exe');
      expect(savedParams.replacedPath, gameFile.path);
      expect(
        (store.state as SetupStoreSuccessState).gameFile.path,
        '/home/me/Games/Hollow/Game.exe',
      );
    },
  );

  test(
    'given no runners were ever searched when the page opens then it does not search by itself',
    () async {
      when(
        () => runnerRepository.getSavedRunners(),
      ).thenAnswer((_) async => const Result.success(null));
      when(() => runnerRepository.findRunners()).thenAnswer(
        (_) async => const Result.success(
          FoundRunnersEntity(runners: [protonRunner], umuLauncherVersion: '1'),
        ),
      );

      final controller = controllerFor(gameFile.path);

      await controller.init();

      expect((store.state as SetupStoreSuccessState).foundRunners, isNull);
      verifyNever(() => runnerRepository.findRunners());

      await controller.findRunners();

      expect(store.selectedRunnerFolder, protonRunner.folder);
    },
  );

  test(
    'given just play is chosen then the game starts and nothing is added',
    () async {
      final controller = controllerFor(gameFile.path);

      await controller.init();

      final hasStarted = await controller.justPlay();
      final playParams =
          verify(() => gameLaunchRepository.play(captureAny())).captured.single
              as PlayGameParamsEntity;

      expect(hasStarted, isTrue);
      expect(playParams.gameId, gameFile.id);
      expect(playParams.runnerFolder, protonRunner.folder);
      verifyNever(() => libraryRepository.addGame(any()));
    },
  );

  test(
    'given add and play is chosen then the added game is the one started',
    () async {
      final controller = controllerFor(gameFile.path);

      await controller.init();
      await controller.addAndPlay();

      final playParams =
          verify(() => gameLaunchRepository.play(captureAny())).captured.single
              as PlayGameParamsEntity;

      expect(addedParams().path, gameFile.path);
      expect(playParams.gameId, 'game-1');
    },
  );

  test(
    'given an .apk when the page opens then an environment new enough is chosen',
    () async {
      const apkFile = GameFileEntity(
        id: 'puzzle-1',
        path: '/apps/puzzle.apk',
        name: 'puzzle',
        folder: '/apps',
        kind: GameFileKindEnum.android,
      );
      const oldDevice = AndroidEnvironmentEntity(
        id: 'emulator:Old',
        name: 'Old',
        kind: AndroidEnvironmentKindEnum.emulator,
        abis: ['x86_64'],
        hasPlayStore: false,
        apiLevel: 21,
      );
      const newDevice = AndroidEnvironmentEntity(
        id: 'emulator:New',
        name: 'New',
        kind: AndroidEnvironmentKindEnum.emulator,
        abis: ['x86_64'],
        hasPlayStore: true,
        apiLevel: 37,
      );

      when(
        () => gameFileRepository.readGameFile(apkFile.path),
      ).thenAnswer((_) async => const Result.success(apkFile));
      when(
        () => gameFileRepository.extractIcon(apkFile),
      ).thenAnswer((_) async => const Result.success(null));
      when(() => gameFileRepository.readApkInfo(apkFile)).thenAnswer(
        (_) async => const Result.success(
          ApkInfoEntity(
            packageName: 'com.puzzle',
            abis: [],
            usesPlayServices: false,
            minSdk: 23,
          ),
        ),
      );
      when(
        () => androidEnvironmentRepository.getSavedEnvironments(),
      ).thenAnswer(
        (_) async => const Result.success(
          FoundAndroidEnvironmentsEntity(
            environments: [oldDevice, newDevice],
            hasAndroidSdk: true,
            isWaydroidInstalled: false,
          ),
        ),
      );
      when(
        () => androidEnvironmentRepository.findRunningEnvironmentIds(),
      ).thenAnswer((_) async => const Result.success({'emulator:New'}));

      await controllerFor(apkFile.path).init();

      final state = store.state as SetupStoreSuccessState;

      expect(store.selectedAndroidEnvironmentId, 'emulator:New');
      expect(state.runningAndroidEnvironmentIds, {'emulator:New'});
      verifyNever(() => runnerRepository.getSavedRunners());
    },
  );

  test(
    'given a big .exe when the page opens then its icon is searched only when asked',
    () async {
      const bigGameFile = GameFileEntity(
        id: 'game-1',
        path: '/downloads/Hollow/Game.exe',
        name: 'Game',
        folder: '/downloads/Hollow',
        kind: GameFileKindEnum.windows,
        byteCount: 2 * 1024 * 1024 * 1024,
      );

      when(
        () => gameFileRepository.readGameFile(bigGameFile.path),
      ).thenAnswer((_) async => const Result.success(bigGameFile));
      when(
        () => gameFileRepository.extractIcon(bigGameFile),
      ).thenAnswer((_) async => Result.success(Uint8List.fromList([1, 2])));

      final controller = controllerFor(bigGameFile.path);

      await controller.init();

      verifyNever(() => gameFileRepository.extractIcon(bigGameFile));

      await controller.iconController.lookForIcon();

      expect(store.icon, [1, 2]);
      expect(store.isLookingForIcon, isFalse);
    },
  );
}
