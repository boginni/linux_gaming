import 'dart:typed_data';

import '../../entities/library/game_file_kind_enum.dart';
import '../../entities/library/game_launch_options_entity.dart';

class AddLibraryGameParamsEntity {
  const AddLibraryGameParamsEntity({
    required this.path,
    required this.name,
    required this.kind,
    this.replacedPath,
    this.runnerFolder,
    this.androidEnvironmentId,
    this.androidPackageName,
    this.icon,
    this.launchOptions = const GameLaunchOptionsEntity(),
  });

  final String path;
  final String name;
  final GameFileKindEnum kind;

  final String? replacedPath;
  final String? runnerFolder;
  final String? androidEnvironmentId;
  final String? androidPackageName;
  final Uint8List? icon;
  final GameLaunchOptionsEntity launchOptions;
}
