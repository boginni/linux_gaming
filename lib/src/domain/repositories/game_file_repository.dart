import 'dart:typed_data';

import 'package:error_handler_with_result/error_handler_with_result.dart';

import '../dto/entities/android/apk_info_entity.dart';
import '../dto/entities/library/copy_progress_entity.dart';
import '../dto/entities/library/game_file_entity.dart';
import '../dto/entities/library/game_folder_summary_entity.dart';
import '../dto/params/setup/copy_game_folder_params_entity.dart';

abstract interface class GameFileRepository {
  Future<Result<GameFileEntity?>> pickGameFile({required String typeLabel});

  Future<Result<GameFileEntity>> readGameFile(String path);

  Future<Result<Uint8List?>> extractIcon(GameFileEntity gameFile);

  Future<Result<ApkInfoEntity>> readApkInfo(GameFileEntity gameFile);

  Future<Result<Uint8List?>> pickIconImage({required String typeLabel});

  Future<Result<String?>> pickGamesFolder();

  Future<Result<String>> findDefaultGamesFolder();

  Future<Result<GameFolderSummaryEntity>> measureGameFolder(String folder);

  /// Copies the game's folder into [CopyGameFolderParamsEntity.gamesFolder], returning its path.
  Future<Result<String>> copyGameFolder(
    CopyGameFolderParamsEntity params, {
    required void Function(CopyProgressEntity progress) onProgress,
  });
}
