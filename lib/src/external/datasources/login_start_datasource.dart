import 'package:platform_io/platform_io.dart';

class LoginStartDatasource {
  const LoginStartDatasource(
    this.files,
    this.host, {
    this.desktopFileName = 'linux_gaming.desktop',
    this.appName = 'Linux Gaming',
    this.backgroundArgument = '--background',
  });

  final FileSystemDatasource files;
  final HostPlatformDatasource host;
  final String desktopFileName;
  final String appName;
  final String backgroundArgument;

  String? get autostartFile {
    final homeFolder = host.homeFolder;

    if (homeFolder == null) {
      return null;
    }

    final configFolder =
        host.environment['XDG_CONFIG_HOME'] ??
        files.join(homeFolder, '.config');

    return files.join(files.join(configFolder, 'autostart'), desktopFileName);
  }

  /// Reads the executable's path for [writeAutostartFile] from `/proc`.
  ///
  /// QUIRK: `platform_io` doesn't give it yet. A bare name is found through
  /// `PATH`, so it is kept as it is.
  Future<String> readExecutablePath() async {
    final commandLine = await files.readString('/proc/self/cmdline');
    final executable = commandLine.split('\u0000').first;
    final isFoundThroughPath = executable.contains('/') == false;

    if (isFoundThroughPath) {
      return executable;
    }

    return files.absolute(executable);
  }

  Future<void> writeAutostartFile(String autostartFile) async {
    final executablePath = await readExecutablePath();

    await files.createFolder(files.parentOf(autostartFile));
    await files.writeString(
      autostartFile,
      '[Desktop Entry]\n'
      'Type=Application\n'
      'Name=$appName\n'
      'Exec="$executablePath" $backgroundArgument\n'
      'X-GNOME-Autostart-enabled=true\n',
    );
  }

  Future<void> deleteAutostartFile(String autostartFile) async {
    final hasAutostartFile = files.fileExists(autostartFile);

    if (hasAutostartFile) {
      await files.deleteFile(autostartFile);
    }
  }
}
