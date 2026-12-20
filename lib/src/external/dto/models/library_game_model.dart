import 'dart:convert';

import '../../../domain/dto/entities/library/game_file_kind_enum.dart';
import '../../../domain/dto/entities/library/library_game_entity.dart';
import 'game_id_model.dart';
import 'game_launch_options_model.dart';

class LibraryGameModel {
  const LibraryGameModel(this.game);

  final LibraryGameEntity game;

  static List<LibraryGameEntity> listFromJson(String libraryJson) {
    final gamesJson = jsonDecode(libraryJson) as List<dynamic>;

    return [
      for (final gameJson in gamesJson.cast<Map<String, dynamic>>())
        LibraryGameModel.fromJson(gameJson).game,
    ];
  }

  static String listToJson(List<LibraryGameEntity> games) => jsonEncode([
    for (final game in games) LibraryGameModel(game).toJson(),
  ]);

  factory LibraryGameModel.fromJson(Map<String, dynamic> gameJson) {
    final path = gameJson['path'] as String;

    return LibraryGameModel(
      LibraryGameEntity(
        id: gameJson['id'] as String? ?? GameIdModel(path).id,
        path: path,
        name: gameJson['name'] as String,
        kind: GameFileKindEnum.values.byName(gameJson['kind'] as String),
        addedAt: DateTime.parse(gameJson['addedAt'] as String),
        runnerFolder: gameJson['runnerFolder'] as String?,
        androidEnvironmentId: gameJson['androidEnvironmentId'] as String?,
        androidPackageName: gameJson['androidPackageName'] as String?,
        launchOptions: GameLaunchOptionsModel.fromJson(
          gameJson['launchOptions'] as Map<String, dynamic>? ?? const {},
        ).launchOptions,
      ),
    );
  }

  Map<String, dynamic> toJson() => {
    'id': game.id,
    'path': game.path,
    'name': game.name,
    'kind': game.kind.name,
    'addedAt': game.addedAt.toIso8601String(),
    'runnerFolder': ?game.runnerFolder,
    'androidEnvironmentId': ?game.androidEnvironmentId,
    'androidPackageName': ?game.androidPackageName,
    'launchOptions': GameLaunchOptionsModel(game.launchOptions).toJson(),
  };
}
