import 'dart:typed_data';

import 'package:error_handler_with_result/error_handler_with_result.dart';

import '../../domain/dto/entities/android/apk_info_entity.dart';
import '../../domain/dto/entities/library/copy_progress_entity.dart';
import '../../domain/dto/entities/library/game_file_entity.dart';
import '../../domain/dto/entities/library/game_folder_summary_entity.dart';
import '../../domain/dto/params/setup/copy_game_folder_params_entity.dart';
import '../../domain/failures/game_file_not_found_failure.dart';
import '../../domain/failures/unsupported_game_file_failure.dart';
import '../../domain/repositories/game_file_repository.dart';
import '../datasources/apk_info_datasource.dart';
import '../datasources/app_folders_datasource.dart';
import '../datasources/game_file_datasource.dart';
import '../datasources/game_folder_datasource.dart';
import '../datasources/game_icon_datasource.dart';
import '../dto/models/game_file_path_model.dart';
import '../dto/models/game_id_model.dart';

class GameFileRepositoryImpl implements GameFileRepository {
  const GameFileRepositoryImpl(
    this.datasource,
    this.iconDatasource,
    this.folderDatasource,
    this.appFolders,
    this.apkInfoDatasource,
  );

  final GameFileDatasource datasource;
  final GameIconDatasource iconDatasource;
  final GameFolderDatasource folderDatasource;
  final AppFoldersDatasource appFolders;
  final ApkInfoDatasource apkInfoDatasource;

  @override
  Future<Result<GameFileEntity?>> pickGameFile({
    required String typeLabel,
  }) async {
    try {
      final pickedPath = await datasource.pickGamePath(typeLabel: typeLabel);

      if (pickedPath == null) {
        return const Result.success(null);
      }

      return await readGameFile(pickedPath);
    } catch (error, stackTrace) {
      return Result.failureFromCatch(error, stackTrace);
    }
  }

  @override
  Future<Result<GameFileEntity>> readGameFile(String path) async {
    try {
      final gameFilePath = GameFilePathModel(path);
      final kind = gameFilePath.kind;

      if (kind == null) {
        return Result.failure(
          UnsupportedGameFileFailure(path, StackTrace.current),
        );
      }

      final isFileMissing = datasource.fileExists(path) == false;

      if (isFileMissing) {
        return Result.failure(
          GameFileNotFoundFailure(path, StackTrace.current),
        );
      }

      return Result.success(
        GameFileEntity(
          id: GameIdModel(path).id,
          path: path,
          name: gameFilePath.nameWithoutExtension,
          folder: gameFilePath.folder,
          kind: kind,
          byteCount: datasource.byteCountOf(path),
        ),
      );
    } catch (error, stackTrace) {
      return Result.failureFromCatch(error, stackTrace);
    }
  }

  @override
  Future<Result<Uint8List?>> extractIcon(GameFileEntity gameFile) async {
    try {
      return Result.success(
        await iconDatasource.extractIcon(gameFile.path, gameFile.kind),
      );
    } catch (error, stackTrace) {
      return Result.failureFromCatch(error, stackTrace);
    }
  }

  @override
  Future<Result<ApkInfoEntity>> readApkInfo(GameFileEntity gameFile) async {
    try {
      final apkInfo = await apkInfoDatasource.readApkInfo(gameFile.path);

      if (apkInfo == null) {
        return Result.failure(
          UnsupportedGameFileFailure(gameFile.path, StackTrace.current),
        );
      }

      return Result.success(apkInfo.toEntity());
    } catch (error, stackTrace) {
      return Result.failureFromCatch(error, stackTrace);
    }
  }

  @override
  Future<Result<Uint8List?>> pickIconImage({required String typeLabel}) async {
    try {
      final imagePath = await datasource.pickImagePath(typeLabel: typeLabel);

      if (imagePath == null) {
        return const Result.success(null);
      }

      return Result.success(await iconDatasource.readImage(imagePath));
    } catch (error, stackTrace) {
      return Result.failureFromCatch(error, stackTrace);
    }
  }

  @override
  Future<Result<String?>> pickGamesFolder() async {
    try {
      return Result.success(await datasource.pickFolder());
    } catch (error, stackTrace) {
      return Result.failureFromCatch(error, stackTrace);
    }
  }

  @override
  Future<Result<String>> findDefaultGamesFolder() async {
    try {
      return Result.success(appFolders.defaultGamesFolder);
    } catch (error, stackTrace) {
      return Result.failureFromCatch(error, stackTrace);
    }
  }

  @override
  Future<Result<GameFolderSummaryEntity>> measureGameFolder(
    String folder,
  ) async {
    try {
      final folderFiles = await folderDatasource.readFolderFiles(folder);

      return Result.success(
        GameFolderSummaryEntity(
          folder: folder,
          fileCount: folderFiles.length,
          byteCount: folderFiles.fold(
            0,
            (byteCount, folderFile) => byteCount + folderFile.byteCount,
          ),
        ),
      );
    } catch (error, stackTrace) {
      return Result.failureFromCatch(error, stackTrace);
    }
  }

  @override
  Future<Result<String>> copyGameFolder(
    CopyGameFolderParamsEntity params, {
    required void Function(CopyProgressEntity progress) onProgress,
  }) async {
    try {
      final gameFilePath = GameFilePathModel(params.gameFilePath);
      final sourceFolder = gameFilePath.folder;
      final targetFolder = folderDatasource.copiedFolderOf(
        sourceFolder,
        params.gamesFolder,
      );
      final folderFiles = await folderDatasource.readFolderFiles(sourceFolder);

      await folderDatasource.copyFolder(
        sourceFolder,
        targetFolder,
        folderFiles,
        onProgress: onProgress,
      );

      return Result.success(gameFilePath.movedTo(targetFolder));
    } catch (error, stackTrace) {
      return Result.failureFromCatch(error, stackTrace);
    }
  }
}
