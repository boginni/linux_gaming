import 'package:error_handler_with_result/error_handler_with_result.dart';

import '../../domain/dto/entities/library/library_game_entity.dart';
import '../../domain/dto/params/library/add_library_game_params_entity.dart';
import '../../domain/repositories/library_repository.dart';
import '../../domain/dto/entities/library/game_file_kind_enum.dart';
import '../datasources/app_folders_datasource.dart';
import '../datasources/game_icon_datasource.dart';
import '../datasources/library_datasource.dart';
import '../dto/models/game_id_model.dart';

class LibraryRepositoryImpl implements LibraryRepository {
  const LibraryRepositoryImpl(
    this.datasource,
    this.iconDatasource,
    this.appFolders, {
    this.currentTime = DateTime.now,
  });

  final LibraryDatasource datasource;
  final GameIconDatasource iconDatasource;
  final AppFoldersDatasource appFolders;
  final DateTime Function() currentTime;

  @override
  Future<Result<List<LibraryGameEntity>>> getGames() async {
    try {
      final games = <LibraryGameEntity>[];

      for (final game in await datasource.getGames()) {
        final savedIcon = await iconDatasource.readIcon(game.id);
        final isGameFileThere = datasource.gameFileExists(game.path);
        final needsIcon = savedIcon == null && isGameFileThere;
        final extractedIcon = needsIcon
            ? await iconDatasource.extractIcon(game.path, game.kind)
            : null;

        if (extractedIcon != null) {
          await iconDatasource.saveIcon(game.id, extractedIcon);
        }

        final isWindowsGame = game.kind == GameFileKindEnum.windows;

        games.add(
          game.copyWith(
            icon: savedIcon ?? extractedIcon,
            prefixFolder: isWindowsGame
                ? appFolders.prefixFolderOf(game.id)
                : null,
          ),
        );
      }

      return Result.success(games);
    } catch (error, stackTrace) {
      return Result.failureFromCatch(error, stackTrace);
    }
  }

  @override
  Future<Result<LibraryGameEntity>> addGame(
    AddLibraryGameParamsEntity params,
  ) async {
    try {
      final savedGames = await datasource.getGames();
      final replacedPaths = {params.path, ?params.replacedPath};
      final replacedGame = savedGames
          .where((game) => replacedPaths.contains(game.path))
          .firstOrNull;
      final addedGame = LibraryGameEntity(
        id: GameIdModel(params.path).id,
        path: params.path,
        name: params.name,
        kind: params.kind,
        addedAt: replacedGame?.addedAt ?? currentTime(),
        runnerFolder: params.runnerFolder,
        androidEnvironmentId: params.androidEnvironmentId,
        androidPackageName: params.androidPackageName,
        icon: params.icon,
        launchOptions: params.launchOptions,
      );
      final otherGames = savedGames.where(
        (game) => replacedPaths.contains(game.path) == false,
      );
      final icon = params.icon;

      if (icon != null) {
        await iconDatasource.saveIcon(addedGame.id, icon);
      }

      await datasource.saveGames([addedGame, ...otherGames]);

      return Result.success(addedGame);
    } catch (error, stackTrace) {
      return Result.failureFromCatch(error, stackTrace);
    }
  }

  @override
  Future<Result<Set<String>>> getGamePaths() async {
    try {
      final games = await datasource.getGames();

      return Result.success({for (final game in games) game.path});
    } catch (error, stackTrace) {
      return Result.failureFromCatch(error, stackTrace);
    }
  }

  @override
  Future<Result<LibraryGameEntity?>> findGameByPath(String path) async {
    try {
      final games = await datasource.getGames();
      final savedGame = games.where((game) => game.path == path).firstOrNull;

      if (savedGame == null) {
        return const Result.success(null);
      }

      final savedIcon = await iconDatasource.readIcon(savedGame.id);

      return Result.success(savedGame.copyWith(icon: savedIcon));
    } catch (error, stackTrace) {
      return Result.failureFromCatch(error, stackTrace);
    }
  }

  @override
  Future<Result<void>> removeGame(String gameId) async {
    try {
      final remainingGames = (await datasource.getGames()).where(
        (game) => game.id != gameId,
      );

      await datasource.saveGames(remainingGames.toList());
      await iconDatasource.deleteIcon(gameId);

      return const Result.success();
    } catch (error, stackTrace) {
      return Result.failureFromCatch(error, stackTrace);
    }
  }
}
