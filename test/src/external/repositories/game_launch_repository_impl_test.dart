import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:linux_gaming/src/domain/dto/entities/android/android_environment_entity.dart';
import 'package:linux_gaming/src/domain/dto/entities/android/android_environment_kind_enum.dart';
import 'package:linux_gaming/src/domain/dto/entities/android/found_android_environments_entity.dart';
import 'package:linux_gaming/src/domain/dto/entities/library/game_file_kind_enum.dart';
import 'package:linux_gaming/src/domain/dto/params/library/play_game_params_entity.dart';
import 'package:linux_gaming/src/domain/failures/android_environment_not_found_failure.dart';
import 'package:linux_gaming/src/domain/failures/game_not_set_up_failure.dart';
import 'package:linux_gaming/src/external/datasources/android_emulator_datasource.dart';
import 'package:linux_gaming/src/external/datasources/emulator_launch_options_datasource.dart';
import 'package:linux_gaming/src/domain/dto/entities/android/emulator_launch_options_entity.dart';
import 'package:linux_gaming/src/external/datasources/game_launch_datasource.dart';
import 'package:linux_gaming/src/external/datasources/saved_android_environments_datasource.dart';
import 'package:linux_gaming/src/external/datasources/waydroid_datasource.dart';
import 'package:linux_gaming/src/external/repositories/game_launch_repository_impl.dart';
import 'package:linux_gaming/src/external/stores/running_games_store.dart';
import 'package:mocktail/mocktail.dart';
import 'package:platform_io/platform_io.dart';

class MockGameLaunchDatasource extends Mock implements GameLaunchDatasource {}

class MockAndroidEmulatorDatasource extends Mock
    implements AndroidEmulatorDatasource {}

class MockWaydroidDatasource extends Mock implements WaydroidDatasource {}

class MockSavedAndroidEnvironmentsDatasource extends Mock
    implements SavedAndroidEnvironmentsDatasource {}

class MockEmulatorLaunchOptionsDatasource extends Mock
    implements EmulatorLaunchOptionsDatasource {}

void main() {
  const windowsGame = PlayGameParamsEntity(
    gameId: 'hollow-1',
    path: '/games/Hollow/Game.exe',
    kind: GameFileKindEnum.windows,
    runnerFolder: '/runners/GE-Proton',
  );
  const androidApp = PlayGameParamsEntity(
    gameId: 'puzzle-1',
    path: '/apps/puzzle.apk',
    kind: GameFileKindEnum.android,
    androidEnvironmentId: 'emulator:Medium_Phone',
    androidPackageName: 'com.puzzle',
  );

  late MockGameLaunchDatasource windowsDatasource;
  late MockAndroidEmulatorDatasource emulatorDatasource;
  late MockSavedAndroidEnvironmentsDatasource environmentsDatasource;
  late MockEmulatorLaunchOptionsDatasource emulatorOptionsDatasource;
  late RunningGamesStore store;
  late GameLaunchRepositoryImpl repository;

  setUp(() {
    windowsDatasource = MockGameLaunchDatasource();
    emulatorDatasource = MockAndroidEmulatorDatasource();
    environmentsDatasource = MockSavedAndroidEnvironmentsDatasource();
    emulatorOptionsDatasource = MockEmulatorLaunchOptionsDatasource();
    store = RunningGamesStore();
    repository = GameLaunchRepositoryImpl(
      windowsDatasource,
      emulatorDatasource,
      MockWaydroidDatasource(),
      environmentsDatasource,
      emulatorOptionsDatasource,
      store: store,
    );
    when(
      () => emulatorOptionsDatasource.getOptions(any()),
    ).thenAnswer((_) async => const EmulatorLaunchOptionsEntity());

    when(() => environmentsDatasource.getEnvironments()).thenAnswer(
      (_) async => const FoundAndroidEnvironmentsEntity(
        environments: [
          AndroidEnvironmentEntity(
            id: 'emulator:Medium_Phone',
            name: 'Medium Phone',
            kind: AndroidEnvironmentKindEnum.emulator,
            abis: ['x86_64'],
            hasPlayStore: true,
            apiLevel: 37,
          ),
        ],
        hasAndroidSdk: true,
        isWaydroidInstalled: false,
      ),
    );
  });

  test(
    'given a Windows game when it starts and exits then watchers see it running, then not',
    () async {
      final gameExit = Completer<int>();
      final runningGameIdsSeen = <Set<String>>[];
      final subscription = repository.watchRunningGameIds().listen(
        runningGameIdsSeen.add,
      );

      when(
        () => windowsDatasource.startGame(
          gameId: 'hollow-1',
          gamePath: windowsGame.path,
          runnerFolder: '/runners/GE-Proton',
        ),
      ).thenAnswer(
        (_) async => StartedProcessEntity(
          stdout: const Stream.empty(),
          stderr: const Stream.empty(),
          stdin: StreamController<List<int>>(),
          exitCode: gameExit.future,
          kill: () => true,
        ),
      );

      await repository.play(windowsGame);
      gameExit.complete(0);
      await pumpEventQueue();

      expect(runningGameIdsSeen, [
        <String>{},
        {'hollow-1'},
        <String>{},
      ]);
      await subscription.cancel();
    },
  );

  test('given a game without a runner then it is not set up', () async {
    final result = await repository.play(
      const PlayGameParamsEntity(
        gameId: 'x',
        path: '/x.exe',
        kind: GameFileKindEnum.windows,
      ),
    );

    expect(result.failure, isA<GameNotSetUpFailure>());
  });

  test(
    'given an Android app on an emulator device then it is installed and opened there',
    () async {
      when(
        () => emulatorDatasource.installAndLaunch(
          deviceName: 'Medium_Phone',
          apkPath: '/apps/puzzle.apk',
          packageName: 'com.puzzle',
          launchOptions: const EmulatorLaunchOptionsEntity(),
        ),
      ).thenAnswer((_) async {
        expect(store.runningGameIds, {'puzzle-1'});
      });

      final result = await repository.play(androidApp);

      expect(result.isSuccess, isTrue);
      expect(store.runningGameIds, isEmpty);
    },
  );

  test(
    'given an Android environment that is gone then it fails saying so',
    () async {
      when(
        () => environmentsDatasource.getEnvironments(),
      ).thenAnswer((_) async => null);

      final result = await repository.play(androidApp);

      expect(result.failure, isA<AndroidEnvironmentNotFoundFailure>());
    },
  );

  test(
    'given a game already starting when its running games are watched then the first event holds it',
    () async {
      store.startingGameIds.add('puzzle-1');

      final firstRunningGameIds = await repository.watchRunningGameIds().first;

      expect(firstRunningGameIds, {'puzzle-1'});
    },
  );
}
