import 'dart:convert';
import 'dart:typed_data';

import 'package:platform_io/platform_io.dart';

import '../../domain/dto/entities/library/game_file_kind_enum.dart';
import '../readers/android_apk_icon_reader.dart';
import '../readers/windows_exe_icon_reader.dart';
import 'app_folders_datasource.dart';

class GameIconDatasource {
  const GameIconDatasource(this.files, this.background, this.appFolders);

  final FileSystemDatasource files;
  final BackgroundWorkDatasource background;
  final AppFoldersDatasource appFolders;

  Future<Uint8List?> extractIcon(
    String gameFilePath,
    GameFileKindEnum kind,
  ) async {
    final gameFileBytes = await files.readBytes(gameFilePath);

    return background.run(
      () => switch (kind) {
        GameFileKindEnum.windows => WindowsExeIconReader(
          gameFileBytes,
        ).readMainIcon(),
        GameFileKindEnum.android => AndroidApkIconReader(
          gameFileBytes,
        ).readLauncherIcon(),
      },
    );
  }

  Future<Uint8List> readImage(String imagePath) => files.readBytes(imagePath);

  /// Saves [icon] as base64 text for [readIcon].
  ///
  /// QUIRK: `platform_io` can't write bytes yet, only text.
  Future<void> saveIcon(String gameId, Uint8List icon) async {
    await files.createFolder(appFolders.iconsFolder);
    await files.writeString(_iconFileOf(gameId), base64Encode(icon));
  }

  Future<Uint8List?> readIcon(String gameId) async {
    final iconFile = _iconFileOf(gameId);

    if (files.fileExists(iconFile) == false) {
      return null;
    }

    return base64Decode(await files.readString(iconFile));
  }

  Future<void> deleteIcon(String gameId) async {
    final iconFile = _iconFileOf(gameId);

    if (files.fileExists(iconFile)) {
      await files.deleteFile(iconFile);
    }
  }

  String _iconFileOf(String gameId) =>
      files.join(appFolders.iconsFolder, '$gameId.base64');
}
