import 'package:error_handler_with_result/error_handler_with_result.dart';

import '../dto/entities/android/android_environment_entity.dart';
import '../dto/entities/android/emulator_launch_options_entity.dart';
import '../dto/entities/android/found_android_environments_entity.dart';

abstract interface class AndroidEnvironmentRepository {
  Future<Result<FoundAndroidEnvironmentsEntity?>> getSavedEnvironments();

  Future<Result<FoundAndroidEnvironmentsEntity>> findEnvironments();

  Future<Result<void>> startEnvironment(AndroidEnvironmentEntity environment);

  Future<Result<void>> stopEnvironment(AndroidEnvironmentEntity environment);

  Future<Result<void>> forceStopEnvironment(
    AndroidEnvironmentEntity environment,
  );

  Future<Result<Set<String>>> findRunningEnvironmentIds();

  Future<Result<EmulatorLaunchOptionsEntity>> getEmulatorLaunchOptions(
    String environmentId,
  );

  Future<Result<void>> saveEmulatorLaunchOptions(
    String environmentId,
    EmulatorLaunchOptionsEntity launchOptions,
  );
}
