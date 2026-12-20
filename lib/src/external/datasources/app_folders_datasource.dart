import 'package:platform_io/platform_io.dart';

class AppFoldersDatasource {
  const AppFoldersDatasource(
    this.files,
    this.host, {
    this.appFolderName = 'linux_gaming',
    this.gamesFolderName = 'Games',
  });

  final FileSystemDatasource files;
  final HostPlatformDatasource host;
  final String appFolderName;
  final String gamesFolderName;

  String get homeFolder {
    final homeFolder = host.homeFolder;

    if (homeFolder == null) {
      throw const LocalFileException('This platform has no home folder');
    }

    return homeFolder;
  }

  String get appDataFolder {
    final dataFolder =
        host.environment['XDG_DATA_HOME'] ??
        files.join(files.join(homeFolder, '.local'), 'share');

    return files.join(dataFolder, appFolderName);
  }

  String get iconsFolder => files.join(appDataFolder, 'icons');

  String get runnersFolder => files.join(appDataFolder, 'runners');

  String get defaultGamesFolder => files.join(homeFolder, gamesFolderName);

  String prefixFolderOf(String gameId) =>
      files.join(files.join(appDataFolder, 'prefixes'), gameId);
}
