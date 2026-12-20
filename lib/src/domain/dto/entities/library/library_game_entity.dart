import 'dart:typed_data';

import '../../params/library/play_game_params_entity.dart';
import 'game_file_kind_enum.dart';
import 'game_launch_options_entity.dart';

class LibraryGameEntity {
  const LibraryGameEntity({
    required this.id,
    required this.path,
    required this.name,
    required this.kind,
    required this.addedAt,
    this.runnerFolder,
    this.androidEnvironmentId,
    this.androidPackageName,
    this.prefixFolder,
    this.icon,
    this.launchOptions = const GameLaunchOptionsEntity(),
  });

  final String id;
  final String path;
  final String name;
  final GameFileKindEnum kind;
  final DateTime addedAt;
  final String? runnerFolder;
  final String? androidEnvironmentId;
  final String? androidPackageName;
  final String? prefixFolder;
  final Uint8List? icon;
  final GameLaunchOptionsEntity launchOptions;

  PlayGameParamsEntity get playParams => PlayGameParamsEntity(
    gameId: id,
    path: path,
    kind: kind,
    runnerFolder: runnerFolder,
    androidEnvironmentId: androidEnvironmentId,
    androidPackageName: androidPackageName,
    launchOptions: launchOptions,
  );

  bool get canBePlayed => playParams.hasWhatItNeeds;

  LibraryGameEntity copyWith({Uint8List? icon, String? prefixFolder}) =>
      LibraryGameEntity(
        id: id,
        path: path,
        name: name,
        kind: kind,
        addedAt: addedAt,
        runnerFolder: runnerFolder,
        androidEnvironmentId: androidEnvironmentId,
        androidPackageName: androidPackageName,
        prefixFolder: prefixFolder ?? this.prefixFolder,
        icon: icon ?? this.icon,
        launchOptions: launchOptions,
      );
}
