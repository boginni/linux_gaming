import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:platform_io/platform_io.dart';

import '../../domain/dto/entities/android/android_environment_entity.dart';
import '../../domain/dto/entities/android/android_environment_kind_enum.dart';
import '../../domain/dto/entities/android/emulator_launch_options_entity.dart';
import '../../domain/dto/entities/android/found_android_environments_entity.dart';
import '../../domain/repositories/android_environment_repository.dart';
import '../datasources/android_emulator_datasource.dart';
import '../datasources/android_sdk_datasource.dart';
import '../datasources/emulator_launch_options_datasource.dart';
import '../datasources/linux_distribution_datasource.dart';
import '../datasources/saved_android_environments_datasource.dart';
import '../datasources/waydroid_datasource.dart';
import '../dto/models/android_setup_commands_model.dart';

class AndroidEnvironmentRepositoryImpl implements AndroidEnvironmentRepository {
  const AndroidEnvironmentRepositoryImpl(
    this.sdkDatasource,
    this.waydroidDatasource,
    this.savedDatasource,
    this.distributionDatasource,
    this.host,
    this.emulatorDatasource,
    this.emulatorLaunchOptionsDatasource,
  );

  final AndroidSdkDatasource sdkDatasource;
  final WaydroidDatasource waydroidDatasource;
  final SavedAndroidEnvironmentsDatasource savedDatasource;
  final LinuxDistributionDatasource distributionDatasource;
  final HostPlatformDatasource host;
  final AndroidEmulatorDatasource emulatorDatasource;
  final EmulatorLaunchOptionsDatasource emulatorLaunchOptionsDatasource;

  @override
  Future<Result<FoundAndroidEnvironmentsEntity?>> getSavedEnvironments() async {
    try {
      return Result.success(await savedDatasource.getEnvironments());
    } catch (error, stackTrace) {
      return Result.failureFromCatch(error, stackTrace);
    }
  }

  @override
  Future<Result<FoundAndroidEnvironmentsEntity>> findEnvironments() async {
    try {
      final isRunningOnLinux = host.platform == HostPlatformEnum.linux;

      if (isRunningOnLinux == false) {
        return Result.failure(
          UnsupportedPlatformFailure(
            'android environments',
            StackTrace.current,
          ),
        );
      }

      final waydroid = await waydroidDatasource.findEnvironment();
      final setupCommands = AndroidSetupCommandsModel(
        distributionFamily: await distributionDatasource.readFamily(),
        sdkManagerBinary: sdkDatasource.sdkManagerBinary,
        avdManagerBinary: sdkDatasource.avdManagerBinary,
      );
      final foundEnvironments = FoundAndroidEnvironmentsEntity(
        emulatorSetupCommands: setupCommands.emulatorCommands,
        waydroidSetupCommands: setupCommands.waydroidCommands,
        hasAndroidSdk: sdkDatasource.emulatorBinary != null,
        isWaydroidInstalled: waydroid != null,
        environments: [
          ...await sdkDatasource.findEmulatorDevices(),
          ?waydroid,
        ],
      );

      await savedDatasource.saveEnvironments(foundEnvironments);

      return Result.success(foundEnvironments);
    } catch (error, stackTrace) {
      return Result.failureFromCatch(error, stackTrace);
    }
  }

  @override
  Future<Result<void>> startEnvironment(
    AndroidEnvironmentEntity environment,
  ) async {
    try {
      switch (environment.kind) {
        case AndroidEnvironmentKindEnum.emulator:
          await emulatorDatasource.startDevice(
            environment.id.replaceFirst('emulator:', ''),
            launchOptions: await emulatorLaunchOptionsDatasource.getOptions(
              environment.id,
            ),
          );
        case AndroidEnvironmentKindEnum.waydroid:
          await waydroidDatasource.showAndroidHomeScreen();
      }

      return const Result.success();
    } catch (error, stackTrace) {
      return Result.failureFromCatch(error, stackTrace);
    }
  }

  @override
  Future<Result<void>> stopEnvironment(
    AndroidEnvironmentEntity environment,
  ) async {
    try {
      switch (environment.kind) {
        case AndroidEnvironmentKindEnum.emulator:
          await emulatorDatasource.stopDevice(
            environment.id.replaceFirst('emulator:', ''),
          );
        case AndroidEnvironmentKindEnum.waydroid:
          await waydroidDatasource.stopSession();
      }

      return const Result.success();
    } catch (error, stackTrace) {
      return Result.failureFromCatch(error, stackTrace);
    }
  }

  @override
  Future<Result<void>> forceStopEnvironment(
    AndroidEnvironmentEntity environment,
  ) async {
    try {
      switch (environment.kind) {
        case AndroidEnvironmentKindEnum.emulator:
          await emulatorDatasource.forceStopDevice(
            environment.id.replaceFirst('emulator:', ''),
          );
        case AndroidEnvironmentKindEnum.waydroid:
          await waydroidDatasource.stopSession();
      }

      return const Result.success();
    } catch (error, stackTrace) {
      return Result.failureFromCatch(error, stackTrace);
    }
  }

  @override
  Future<Result<Set<String>>> findRunningEnvironmentIds() async {
    try {
      final isRunningOnLinux = host.platform == HostPlatformEnum.linux;

      if (isRunningOnLinux == false) {
        return const Result.success({});
      }

      final runningDeviceNames = await emulatorDatasource
          .findRunningDeviceNames();
      final isWaydroidRunning = await waydroidDatasource.isSessionRunning();

      return Result.success({
        for (final deviceName in runningDeviceNames) 'emulator:$deviceName',
        if (isWaydroidRunning) waydroidDatasource.environmentId,
      });
    } catch (error, stackTrace) {
      return Result.failureFromCatch(error, stackTrace);
    }
  }

  @override
  Future<Result<EmulatorLaunchOptionsEntity>> getEmulatorLaunchOptions(
    String environmentId,
  ) async {
    try {
      return Result.success(
        await emulatorLaunchOptionsDatasource.getOptions(environmentId),
      );
    } catch (error, stackTrace) {
      return Result.failureFromCatch(error, stackTrace);
    }
  }

  @override
  Future<Result<void>> saveEmulatorLaunchOptions(
    String environmentId,
    EmulatorLaunchOptionsEntity launchOptions,
  ) async {
    try {
      return Result.success(
        await emulatorLaunchOptionsDatasource.saveOptions(
          environmentId,
          launchOptions,
        ),
      );
    } catch (error, stackTrace) {
      return Result.failureFromCatch(error, stackTrace);
    }
  }
}
