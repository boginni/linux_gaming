import 'dart:async';

import 'package:error_handler_with_result/error_handler_with_result.dart';

import '../../domain/dto/entities/android/android_environment_kind_enum.dart';
import '../../domain/dto/entities/library/game_file_kind_enum.dart';
import '../../domain/dto/params/library/play_game_params_entity.dart';
import '../../domain/failures/android_environment_not_found_failure.dart';
import '../../domain/failures/game_not_set_up_failure.dart';
import '../../domain/repositories/game_launch_repository.dart';
import '../datasources/android_emulator_datasource.dart';
import '../datasources/emulator_launch_options_datasource.dart';
import '../datasources/game_launch_datasource.dart';
import '../datasources/saved_android_environments_datasource.dart';
import '../datasources/waydroid_datasource.dart';
import '../stores/running_games_store.dart';

class GameLaunchRepositoryImpl implements GameLaunchRepository {
  const GameLaunchRepositoryImpl(
    this.windowsDatasource,
    this.emulatorDatasource,
    this.waydroidDatasource,
    this.androidEnvironmentsDatasource,
    this.emulatorLaunchOptionsDatasource, {
    required this.store,
  });

  final GameLaunchDatasource windowsDatasource;
  final AndroidEmulatorDatasource emulatorDatasource;
  final WaydroidDatasource waydroidDatasource;
  final SavedAndroidEnvironmentsDatasource androidEnvironmentsDatasource;
  final EmulatorLaunchOptionsDatasource emulatorLaunchOptionsDatasource;
  final RunningGamesStore store;

  @override
  Future<Result<void>> play(PlayGameParamsEntity params) async {
    try {
      if (params.hasWhatItNeeds == false) {
        return Result.failure(
          GameNotSetUpFailure(params.gameId, StackTrace.current),
        );
      }

      if (store.runningGameIds.contains(params.gameId)) {
        return const Result.success();
      }

      return switch (params.kind) {
        GameFileKindEnum.windows => await playWindowsGame(params),
        GameFileKindEnum.android => await playAndroidApp(params),
      };
    } catch (error, stackTrace) {
      return Result.failureFromCatch(error, stackTrace);
    }
  }

  @override
  Future<Result<String?>> describeLaunchCommand(
    PlayGameParamsEntity params,
  ) async {
    try {
      final runnerFolder = params.runnerFolder;
      final isWindowsGame = params.kind == GameFileKindEnum.windows;

      if (isWindowsGame == false || runnerFolder == null) {
        return const Result.success(null);
      }

      final launchCommand = windowsDatasource.buildLaunchCommand(
        gameId: params.gameId,
        gamePath: params.path,
        runnerFolder: runnerFolder,
        launchOptions: params.launchOptions,
      );

      return Result.success(launchCommand.toShellText());
    } catch (error, stackTrace) {
      return Result.failureFromCatch(error, stackTrace);
    }
  }

  Future<Result<void>> playWindowsGame(PlayGameParamsEntity params) async {
    final startedGame = await windowsDatasource.startGame(
      gameId: params.gameId,
      gamePath: params.path,
      runnerFolder: params.runnerFolder ?? '',
      launchOptions: params.launchOptions,
    );

    store.processesByGameId[params.gameId] = startedGame;
    store.runningGameIdsChanges.add(store.runningGameIds);
    unawaited(startedGame.stdout.drain<void>());
    unawaited(startedGame.stderr.drain<void>());
    unawaited(
      startedGame.exitCode.then((exitCode) {
        store.processesByGameId.remove(params.gameId);
        store.runningGameIdsChanges.add(store.runningGameIds);
      }),
    );

    return const Result.success();
  }

  Future<Result<void>> playAndroidApp(PlayGameParamsEntity params) async {
    final environmentId = params.androidEnvironmentId ?? '';
    final savedEnvironments = await androidEnvironmentsDatasource
        .getEnvironments();
    final environment = savedEnvironments?.environments
        .where((environment) => environment.id == environmentId)
        .firstOrNull;

    if (environment == null) {
      return Result.failure(
        AndroidEnvironmentNotFoundFailure(environmentId, StackTrace.current),
      );
    }

    store.startingGameIds.add(params.gameId);
    store.runningGameIdsChanges.add(store.runningGameIds);

    try {
      final packageName = params.androidPackageName ?? '';

      switch (environment.kind) {
        case AndroidEnvironmentKindEnum.emulator:
          await emulatorDatasource.installAndLaunch(
            deviceName: environment.id.replaceFirst('emulator:', ''),
            apkPath: params.path,
            packageName: packageName,
            launchOptions: await emulatorLaunchOptionsDatasource.getOptions(
              environment.id,
            ),
          );
        case AndroidEnvironmentKindEnum.waydroid:
          await waydroidDatasource.installAndLaunch(
            apkPath: params.path,
            packageName: packageName,
          );
      }
    } finally {
      store.startingGameIds.remove(params.gameId);
      store.runningGameIdsChanges.add(store.runningGameIds);
    }

    return const Result.success();
  }

  @override
  Stream<Set<String>> watchRunningGameIds() {
    return Stream.multi((watcher) {
      watcher
        ..add(store.runningGameIds)
        ..addStream(store.runningGameIdsChanges.stream);
    });
  }
}
