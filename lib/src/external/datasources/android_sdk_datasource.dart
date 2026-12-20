import 'package:path/path.dart' as p;
import 'package:platform_io/platform_io.dart';

import '../../domain/dto/entities/android/android_environment_entity.dart';
import '../../domain/dto/entities/android/android_environment_kind_enum.dart';
import '../dto/models/avd_config_model.dart';

class AndroidSdkDatasource {
  const AndroidSdkDatasource(this.files, this.host);

  final FileSystemDatasource files;
  final HostPlatformDatasource host;

  String? get sdkFolder {
    final homeFolder = host.homeFolder;
    final candidateFolders = [
      ?host.environment['ANDROID_HOME'],
      ?host.environment['ANDROID_SDK_ROOT'],
      if (homeFolder != null) files.join(homeFolder, 'Android/Sdk'),
    ];

    return candidateFolders.where(files.folderExists).firstOrNull;
  }

  String? get emulatorBinary {
    final sdkFolder = this.sdkFolder;

    if (sdkFolder == null) {
      return null;
    }

    final emulatorBinary = files.join(sdkFolder, 'emulator/emulator');

    return files.fileExists(emulatorBinary) ? emulatorBinary : null;
  }

  String? get adbBinary {
    final sdkFolder = this.sdkFolder;

    if (sdkFolder == null) {
      return null;
    }

    final adbBinary = files.join(sdkFolder, 'platform-tools/adb');

    return files.fileExists(adbBinary) ? adbBinary : null;
  }

  String? get sdkManagerBinary => _commandLineTool('sdkmanager');

  String? get avdManagerBinary => _commandLineTool('avdmanager');

  String? _commandLineTool(String toolName) {
    final sdkFolder = this.sdkFolder;

    if (sdkFolder == null) {
      return null;
    }

    final toolFile = files.join(
      sdkFolder,
      'cmdline-tools/latest/bin/$toolName',
    );

    return files.fileExists(toolFile) ? toolFile : null;
  }

  String? get avdFolder {
    final homeFolder = host.homeFolder;
    final avdFolder =
        host.environment['ANDROID_AVD_HOME'] ??
        (homeFolder == null ? null : files.join(homeFolder, '.android/avd'));

    if (avdFolder == null) {
      return null;
    }

    return files.folderExists(avdFolder) ? avdFolder : null;
  }

  /// Lists the emulator's devices in [avdFolder] from their `config.ini`.
  ///
  /// QUIRK: each `<name>.ini` beside the folders gives its device's `path=`.
  Future<List<AndroidEnvironmentEntity>> findEmulatorDevices() async {
    final avdFolder = this.avdFolder;

    if (avdFolder == null) {
      return const [];
    }

    final devices = <AndroidEnvironmentEntity>[];
    final deviceFiles = files
        .listFolder(avdFolder)
        .where((path) => path.endsWith('.ini'));

    for (final deviceFile in deviceFiles) {
      final deviceName = p.basenameWithoutExtension(deviceFile);
      final pointer = AvdConfigModel.fromText(
        await files.readString(deviceFile),
      );
      final deviceFolder =
          pointer.valueOf('path') ?? files.join(avdFolder, '$deviceName.avd');
      final configFile = files.join(deviceFolder, 'config.ini');

      if (files.fileExists(configFile) == false) {
        continue;
      }

      final config = AvdConfigModel.fromText(
        await files.readString(configFile),
      );

      devices.add(
        AndroidEnvironmentEntity(
          id: 'emulator:$deviceName',
          emulatorDeviceName: deviceName,
          name: config.valueOf('avd.ini.displayname') ?? deviceName,
          kind: AndroidEnvironmentKindEnum.emulator,
          abis: [?config.valueOf('abi.type')],
          hasPlayStore: config.valueOf('PlayStore.enabled') == 'true',
          apiLevel: config.apiLevel,
        ),
      );
    }

    return devices;
  }
}
