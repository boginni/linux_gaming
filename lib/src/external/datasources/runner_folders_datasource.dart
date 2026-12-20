import 'package:path/path.dart' as p;
import 'package:platform_io/platform_io.dart';

import '../../domain/dto/entities/runners/runner_entity.dart';
import '../../domain/dto/entities/runners/runner_kind_enum.dart';
import '../../domain/dto/entities/runners/runner_location_enum.dart';
import '../dto/models/runner_search_folder_model.dart';

class RunnerFoldersDatasource {
  const RunnerFoldersDatasource(
    this.files,
    this.host, {
    this.appFolderName = 'linux_gaming',
  });

  final FileSystemDatasource files;
  final HostPlatformDatasource host;
  final String appFolderName;

  List<RunnerSearchFolderModel> searchFolders() {
    final homeFolder = host.homeFolder;

    if (homeFolder == null) {
      return const [];
    }

    final dataFolder =
        host.environment['XDG_DATA_HOME'] ??
        files.join(files.join(homeFolder, '.local'), 'share');
    final steamFolder = files.join(dataFolder, 'Steam');
    final flatpakSteamFolder = files.join(
      homeFolder,
      '.var/app/com.valvesoftware.Steam/data/Steam',
    );

    return [
      RunnerSearchFolderModel(
        path: files.join(files.join(dataFolder, appFolderName), 'runners'),
        location: RunnerLocationEnum.appFolder,
      ),
      RunnerSearchFolderModel(
        path: files.join(steamFolder, 'compatibilitytools.d'),
        location: RunnerLocationEnum.steam,
      ),
      RunnerSearchFolderModel(
        path: files.join(steamFolder, 'steamapps/common'),
        location: RunnerLocationEnum.steam,
      ),
      RunnerSearchFolderModel(
        path: files.join(flatpakSteamFolder, 'compatibilitytools.d'),
        location: RunnerLocationEnum.steam,
      ),
      RunnerSearchFolderModel(
        path: files.join(flatpakSteamFolder, 'steamapps/common'),
        location: RunnerLocationEnum.steam,
      ),
    ];
  }

  Future<List<RunnerEntity>> findRunnersIn(
    RunnerSearchFolderModel searchFolder,
  ) async {
    final isSearchFolderMissing =
        files.folderExists(searchFolder.path) == false;

    if (isSearchFolderMissing) {
      return const [];
    }

    final runners = <RunnerEntity>[];

    for (final folder in files.listFolder(searchFolder.path)) {
      final hasProtonScript = files.fileExists(files.join(folder, 'proton'));
      final hasWineBinary = files.fileExists(
        files.join(files.join(folder, 'bin'), 'wine'),
      );

      if (hasProtonScript) {
        runners.add(
          RunnerEntity(
            name: p.basename(folder),
            folder: folder,
            kind: RunnerKindEnum.proton,
            location: searchFolder.location,
            version: await _readProtonVersion(folder),
          ),
        );

        continue;
      }

      if (hasWineBinary) {
        runners.add(
          RunnerEntity(
            name: p.basename(folder),
            folder: folder,
            kind: RunnerKindEnum.wine,
            location: searchFolder.location,
          ),
        );
      }
    }

    return runners;
  }

  /// QUIRK: Proton's `version` file reads `<build timestamp> <version>`.
  Future<String?> _readProtonVersion(String folder) async {
    final versionFile = files.join(folder, 'version');
    final isVersionFileMissing = files.fileExists(versionFile) == false;

    if (isVersionFileMissing) {
      return null;
    }

    final versionText = await files.readString(versionFile);
    final versionWords = versionText.trim().split(' ');

    return versionWords.last;
  }
}
