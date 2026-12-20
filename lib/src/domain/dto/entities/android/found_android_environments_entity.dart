import 'android_environment_entity.dart';
import 'android_environment_kind_enum.dart';
import 'setup_command_entity.dart';

class FoundAndroidEnvironmentsEntity {
  const FoundAndroidEnvironmentsEntity({
    required this.environments,
    required this.hasAndroidSdk,
    required this.isWaydroidInstalled,
    this.emulatorSetupCommands = const [],
    this.waydroidSetupCommands = const [],
  });

  final List<AndroidEnvironmentEntity> environments;
  final bool hasAndroidSdk;
  final bool isWaydroidInstalled;
  final List<SetupCommandEntity> emulatorSetupCommands;
  final List<SetupCommandEntity> waydroidSetupCommands;

  List<AndroidEnvironmentEntity> ofKind(AndroidEnvironmentKindEnum kind) =>
      environments.where((environment) => environment.kind == kind).toList();
}
