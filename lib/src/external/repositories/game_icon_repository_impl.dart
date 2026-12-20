import 'dart:typed_data';

import 'package:error_handler_with_result/error_handler_with_result.dart';

import '../../domain/repositories/game_icon_repository.dart';
import '../datasources/game_icon_datasource.dart';
import '../dto/models/game_file_path_model.dart';

class GameIconRepositoryImpl implements GameIconRepository {
  const GameIconRepositoryImpl(this.iconDatasource);

  final GameIconDatasource iconDatasource;

  @override
  Future<Result<Uint8List?>> extractIconOf(String gameFilePath) async {
    try {
      final kind = GameFilePathModel(gameFilePath).kind;

      if (kind == null) {
        return const Result.success(null);
      }

      return Result.success(
        await iconDatasource.extractIcon(gameFilePath, kind),
      );
    } catch (error, stackTrace) {
      return Result.failureFromCatch(error, stackTrace);
    }
  }
}
