import 'package:platform_io/platform_io.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../domain/dto/entities/library/library_game_entity.dart';
import '../dto/models/library_game_model.dart';

class LibraryDatasource {
  const LibraryDatasource(
    this.preferences,
    this.files, {
    this.libraryKey = 'library',
  });

  final SharedPreferencesAsync preferences;
  final FileSystemDatasource files;
  final String libraryKey;

  Future<List<LibraryGameEntity>> getGames() async {
    final libraryJson = await preferences.getString(libraryKey);

    if (libraryJson == null) {
      return const [];
    }

    return LibraryGameModel.listFromJson(libraryJson);
  }

  Future<void> saveGames(List<LibraryGameEntity> games) =>
      preferences.setString(libraryKey, LibraryGameModel.listToJson(games));

  bool gameFileExists(String path) => files.fileExists(path);
}
