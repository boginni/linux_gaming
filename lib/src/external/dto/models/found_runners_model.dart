import 'dart:convert';

import '../../../domain/dto/entities/runners/found_runners_entity.dart';
import '../../../domain/dto/entities/runners/runner_entity.dart';
import '../../../domain/dto/entities/runners/runner_kind_enum.dart';
import '../../../domain/dto/entities/runners/runner_location_enum.dart';

class FoundRunnersModel {
  const FoundRunnersModel(this.foundRunners);

  static FoundRunnersEntity fromJsonText(String jsonText) {
    final foundJson = jsonDecode(jsonText) as Map<String, dynamic>;
    final runnersJson = (foundJson['runners'] as List<dynamic>)
        .cast<Map<String, dynamic>>();

    return FoundRunnersEntity(
      umuLauncherVersion: foundJson['umuLauncherVersion'] as String?,
      runners: [
        for (final runnerJson in runnersJson)
          RunnerEntity(
            name: runnerJson['name'] as String,
            folder: runnerJson['folder'] as String,
            kind: RunnerKindEnum.values.byName(runnerJson['kind'] as String),
            location: RunnerLocationEnum.values.byName(
              runnerJson['location'] as String,
            ),
            version: runnerJson['version'] as String?,
          ),
      ],
    );
  }

  final FoundRunnersEntity foundRunners;

  String toJsonText() => jsonEncode({
    'umuLauncherVersion': ?foundRunners.umuLauncherVersion,
    'runners': [
      for (final runner in foundRunners.runners)
        {
          'name': runner.name,
          'folder': runner.folder,
          'kind': runner.kind.name,
          'location': runner.location.name,
          'version': ?runner.version,
        },
    ],
  });
}
