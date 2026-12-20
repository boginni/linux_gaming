import 'package:feature_custom_file_picker/feature_custom_file_picker.dart';
import 'package:flutter/material.dart';

import '../../../domain/repositories/game_icon_repository.dart';
import '../../../domain/repositories/library_repository.dart';
import '../components/game_file_icon_widget.dart';
import 'game_file_icon_store.dart';

/// A file picker plugin showing game files' icons, from [GameFileIconStore].
///
/// MEASURED: reading a file is needed for its icon, so files above
/// [largestFileReadForIcon] keep the usual icon.
class GameFileIconReader extends FilePickerPlugin {
  GameFileIconReader(
    this.gameIconRepository,
    this.libraryRepository, {
    required this.store,
    this.largestFileReadForIcon = 256 * 1024 * 1024,
    this.gameFileExtensions = const ['.exe', '.apk'],
  });

  final GameIconRepository gameIconRepository;
  final LibraryRepository libraryRepository;
  final int largestFileReadForIcon;
  final List<String> gameFileExtensions;
  final GameFileIconStore store;

  @override
  Future<void> folderShown(List<FileEntryEntity> entries) async {
    final gamePathsResult = await libraryRepository.getGamePaths();

    if (gamePathsResult.isSuccess) {
      store.libraryGamePaths
        ..clear()
        ..addAll(gamePathsResult.success);
    }

    final gameFileEntries = entries
        .where(isGameFile)
        .where(
          (fileEntry) => store.iconsByPath.containsKey(fileEntry.path) == false,
        );

    await Future.wait(gameFileEntries.map(readIcon));
  }

  bool isGameFile(FileEntryEntity fileEntry) {
    final lowerCaseName = fileEntry.name.toLowerCase();
    final hasGameExtension = gameFileExtensions.any(lowerCaseName.endsWith);

    return fileEntry.isFolder == false && hasGameExtension;
  }

  Future<void> readIcon(FileEntryEntity fileEntry) async {
    store.iconsByPath[fileEntry.path] = null;

    if (fileEntry.size > largestFileReadForIcon) {
      return;
    }

    final iconResult = await gameIconRepository.extractIconOf(fileEntry.path);

    if (iconResult.isSuccess) {
      store.iconsByPath[fileEntry.path] = iconResult.success;
    }
  }

  @override
  Widget? icon(BuildContext context, FileEntryEntity entry) {
    if (isGameFile(entry) == false) {
      return null;
    }

    return GameFileIconWidget(
      icon: store.iconsByPath[entry.path],
      isAndroidApp: entry.name.toLowerCase().endsWith('.apk'),
      isInLibrary: store.libraryGamePaths.contains(entry.path),
    );
  }

  @override
  void closed() => store.iconsByPath.clear();
}
