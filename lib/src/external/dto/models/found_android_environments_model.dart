import 'dart:convert';

import '../../../domain/dto/entities/android/android_environment_entity.dart';
import '../../../domain/dto/entities/android/android_environment_kind_enum.dart';
import '../../../domain/dto/entities/android/found_android_environments_entity.dart';
import '../../../domain/dto/entities/android/setup_command_entity.dart';
import '../../../domain/dto/entities/android/setup_step_enum.dart';

class FoundAndroidEnvironmentsModel {
  const FoundAndroidEnvironmentsModel(this.foundEnvironments);

  static FoundAndroidEnvironmentsEntity fromJsonText(String jsonText) {
    final foundJson = jsonDecode(jsonText) as Map<String, dynamic>;
    final environmentsJson = (foundJson['environments'] as List<dynamic>)
        .cast<Map<String, dynamic>>();

    return FoundAndroidEnvironmentsEntity(
      hasAndroidSdk: foundJson['hasAndroidSdk'] as bool? ?? false,
      isWaydroidInstalled: foundJson['isWaydroidInstalled'] as bool? ?? false,
      emulatorSetupCommands: _commandsFromJson(
        foundJson['emulatorSetupCommands'],
      ),
      waydroidSetupCommands: _commandsFromJson(
        foundJson['waydroidSetupCommands'],
      ),
      environments: [
        for (final environmentJson in environmentsJson)
          AndroidEnvironmentEntity(
            id: environmentJson['id'] as String,
            name: environmentJson['name'] as String,
            kind: AndroidEnvironmentKindEnum.values.byName(
              environmentJson['kind'] as String,
            ),
            abis: (environmentJson['abis'] as List<dynamic>).cast<String>(),
            hasPlayStore: environmentJson['hasPlayStore'] as bool? ?? false,
            apiLevel: environmentJson['apiLevel'] as int?,
            emulatorDeviceName: _emulatorDeviceNameFromJson(environmentJson),
          ),
      ],
    );
  }

  static String? _emulatorDeviceNameFromJson(
    Map<String, dynamic> environmentJson,
  ) {
    final savedDeviceName = environmentJson['emulatorDeviceName'] as String?;
    final environmentId = environmentJson['id'] as String;
    final isSavedBeforeDeviceNames =
        savedDeviceName == null && environmentId.startsWith('emulator:');

    if (isSavedBeforeDeviceNames) {
      return environmentId.replaceFirst('emulator:', '');
    }

    return savedDeviceName;
  }

  static List<SetupCommandEntity> _commandsFromJson(Object? commandsJson) {
    final commandList = commandsJson is List<dynamic> ? commandsJson : const [];

    return [
      for (final commandJson in commandList.cast<Map<String, dynamic>>())
        SetupCommandEntity(
          step: SetupStepEnum.values.byName(commandJson['step'] as String),
          command: commandJson['command'] as String,
        ),
    ];
  }

  final FoundAndroidEnvironmentsEntity foundEnvironments;

  List<Map<String, String>> _commandsToJson(
    List<SetupCommandEntity> commands,
  ) => [
    for (final command in commands)
      {'step': command.step.name, 'command': command.command},
  ];

  String toJsonText() => jsonEncode({
    'hasAndroidSdk': foundEnvironments.hasAndroidSdk,
    'isWaydroidInstalled': foundEnvironments.isWaydroidInstalled,
    'emulatorSetupCommands': _commandsToJson(
      foundEnvironments.emulatorSetupCommands,
    ),
    'waydroidSetupCommands': _commandsToJson(
      foundEnvironments.waydroidSetupCommands,
    ),
    'environments': [
      for (final environment in foundEnvironments.environments)
        {
          'id': environment.id,
          'name': environment.name,
          'kind': environment.kind.name,
          'abis': environment.abis,
          'hasPlayStore': environment.hasPlayStore,
          'apiLevel': ?environment.apiLevel,
          'emulatorDeviceName': ?environment.emulatorDeviceName,
        },
    ],
  });
}
