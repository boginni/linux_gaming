import 'package:error_handler_with_result/error_handler_with_result.dart';

import '../dto/entities/runners/found_runners_entity.dart';
import '../dto/entities/runners/runner_entity.dart';

abstract interface class RunnerRepository {
  Future<Result<FoundRunnersEntity?>> getSavedRunners();

  Future<Result<FoundRunnersEntity>> findRunners();

  Future<Result<String>> getAppRunnersFolder();

  Future<Result<FoundRunnersEntity>> copyRunnerToAppFolder(RunnerEntity runner);

  Future<Result<FoundRunnersEntity>> removeRunnerCopy(RunnerEntity runner);
}
