import 'android_environment_kind_enum.dart';

class AndroidEnvironmentEntity {
  const AndroidEnvironmentEntity({
    required this.id,
    required this.name,
    required this.kind,
    required this.abis,
    required this.hasPlayStore,
    this.apiLevel,
    this.emulatorDeviceName,
  });

  final String id;
  final String name;
  final AndroidEnvironmentKindEnum kind;
  final List<String> abis;
  final bool hasPlayStore;

  final int? apiLevel;
  final String? emulatorDeviceName;
}
