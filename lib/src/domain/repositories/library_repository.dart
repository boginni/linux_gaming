import 'package:error_handler_with_result/error_handler_with_result.dart';

import '../dto/entities/library/library_game_entity.dart';
import '../dto/params/library/add_library_game_params_entity.dart';

abstract interface class LibraryRepository {
  Future<Result<List<LibraryGameEntity>>> getGames();

  Future<Result<LibraryGameEntity>> addGame(AddLibraryGameParamsEntity params);

  Future<Result<void>> removeGame(String gameId);

  Future<Result<Set<String>>> getGamePaths();

  Future<Result<LibraryGameEntity?>> findGameByPath(String path);
}
