import 'package:platform_io/platform_io.dart';

import '../dto/models/folder_file_model.dart';

/// A walk listing every file under a folder, down to [maximumDepth].
///
/// QUIRK: links are followed, so the depth limit stops a link to a parent.
class FolderTreeReader {
  const FolderTreeReader(
    this.files, {
    this.maximumDepth = 32,
  });

  final FileSystemDatasource files;
  final int maximumDepth;

  List<FolderFileModel> readFiles(String folder) {
    final foundFiles = <FolderFileModel>[];
    final foldersToRead = [folder];
    final folderDepths = [0];

    while (foldersToRead.isNotEmpty) {
      final currentFolder = foldersToRead.removeLast();
      final currentDepth = folderDepths.removeLast();

      for (final path in files.listFolder(currentFolder)) {
        final pathStat = files.stat(path);
        final isFolder = pathStat?.kind == FileKindEnum.folder;
        final isFile = pathStat?.kind == FileKindEnum.file;

        if (isFolder && currentDepth < maximumDepth) {
          foldersToRead.add(path);
          folderDepths.add(currentDepth + 1);
        }

        if (isFile) {
          foundFiles.add(
            FolderFileModel(path: path, byteCount: pathStat?.size ?? 0),
          );
        }
      }
    }

    return foundFiles;
  }
}
