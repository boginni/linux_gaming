import 'package:path/path.dart' as p;
import 'package:platform_io/platform_io.dart';

import '../../domain/dto/entities/library/copy_progress_entity.dart';
import '../../domain/failures/game_folder_already_exists_failure.dart';
import '../dto/models/folder_file_model.dart';
import '../readers/folder_tree_reader.dart';

class GameFolderDatasource {
  const GameFolderDatasource(this.files, this.background);

  final FileSystemDatasource files;
  final BackgroundWorkDatasource background;

  Future<List<FolderFileModel>> readFolderFiles(String folder) {
    final fileSystem = files;

    return background.run(() => FolderTreeReader(fileSystem).readFiles(folder));
  }

  String copiedFolderOf(String folder, String gamesFolder) =>
      files.join(gamesFolder, p.basename(folder));

  /// Copies [folderFiles] into [targetFolder], deleting a half-done copy on failure.
  Future<void> copyFolder(
    String folder,
    String targetFolder,
    List<FolderFileModel> folderFiles, {
    required void Function(CopyProgressEntity progress) onProgress,
  }) async {
    final isTargetTaken =
        files.folderExists(targetFolder) || files.fileExists(targetFolder);

    if (isTargetTaken) {
      throw GameFolderAlreadyExistsFailure(targetFolder, StackTrace.current);
    }

    final totalBytes = folderFiles.fold(
      0,
      (byteCount, folderFile) => byteCount + folderFile.byteCount,
    );
    var copiedBytes = 0;

    try {
      for (final folderFile in folderFiles) {
        final targetFile = p.join(
          targetFolder,
          p.relative(folderFile.path, from: folder),
        );

        await files.createFolder(files.parentOf(targetFile));
        await files.copyFile(folderFile.path, targetFile);
        copiedBytes += folderFile.byteCount;
        onProgress(
          CopyProgressEntity(copiedBytes: copiedBytes, totalBytes: totalBytes),
        );
      }
    } on Object {
      final hasHalfCopy = files.folderExists(targetFolder);

      if (hasHalfCopy) {
        await files.deleteFolder(targetFolder);
      }

      rethrow;
    }
  }
}
