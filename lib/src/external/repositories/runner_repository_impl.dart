import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:platform_io/platform_io.dart';

import '../../domain/dto/entities/runners/found_runners_entity.dart';
import '../../domain/dto/entities/runners/runner_entity.dart';
import '../../domain/repositories/runner_repository.dart';
import '../datasources/launcher_tools_datasource.dart';
import '../datasources/runner_copy_datasource.dart';
import '../datasources/runner_folders_datasource.dart';
import '../datasources/saved_runners_datasource.dart';

class RunnerRepositoryImpl implements RunnerRepository {
  const RunnerRepositoryImpl(
    this.foldersDatasource,
    this.launcherToolsDatasource,
    this.savedDatasource,
    this.copyDatasource,
    this.host,
  );

  final RunnerFoldersDatasource foldersDatasource;
  final LauncherToolsDatasource launcherToolsDatasource;
  final SavedRunnersDatasource savedDatasource;
  final RunnerCopyDatasource copyDatasource;
  final HostPlatformDatasource host;

  @override
  Future<Result<FoundRunnersEntity?>> getSavedRunners() async {
    try {
      return Result.success(await savedDatasource.getRunners());
    } catch (error, stackTrace) {
      return Result.failureFromCatch(error, stackTrace);
    }
  }

  @override
  Future<Result<FoundRunnersEntity>> findRunners() async {
    try {
      final isRunningOnLinux = host.platform == HostPlatformEnum.linux;

      if (isRunningOnLinux == false) {
        return Result.failure(
          UnsupportedPlatformFailure('runners', StackTrace.current),
        );
      }

      final runners = <RunnerEntity>[];
      final runnerKeysSeen = <String>{};

      for (final searchFolder in foldersDatasource.searchFolders()) {
        final runnersInFolder = [
          ...await foldersDatasource.findRunnersIn(searchFolder),
        ];

        runnersInFolder.sort(
          (runner, otherRunner) =>
              otherRunner.compareNameReadingNumbers(runner),
        );

        for (final runner in runnersInFolder) {
          final isFirstWithThisName = runnerKeysSeen.add(
            '${runner.location.name}/${runner.name}',
          );

          if (isFirstWithThisName) {
            runners.add(runner);
          }
        }
      }

      final systemWine = await launcherToolsDatasource.findSystemWine();
      final foundRunners = FoundRunnersEntity(
        runners: [...runners, ?systemWine],
        umuLauncherVersion: await launcherToolsDatasource
            .findUmuLauncherVersion(),
      );

      await savedDatasource.saveRunners(foundRunners);

      return Result.success(foundRunners);
    } catch (error, stackTrace) {
      return Result.failureFromCatch(error, stackTrace);
    }
  }

  @override
  Future<Result<String>> getAppRunnersFolder() async {
    try {
      return Result.success(copyDatasource.appRunnersFolder);
    } catch (error, stackTrace) {
      return Result.failureFromCatch(error, stackTrace);
    }
  }

  @override
  Future<Result<FoundRunnersEntity>> copyRunnerToAppFolder(
    RunnerEntity runner,
  ) async {
    try {
      await copyDatasource.copyRunner(runner.folder);

      return await findRunners();
    } catch (error, stackTrace) {
      return Result.failureFromCatch(error, stackTrace);
    }
  }

  @override
  Future<Result<FoundRunnersEntity>> removeRunnerCopy(
    RunnerEntity runner,
  ) async {
    try {
      await copyDatasource.deleteRunnerCopy(runner.folder);

      return await findRunners();
    } catch (error, stackTrace) {
      return Result.failureFromCatch(error, stackTrace);
    }
  }
}
