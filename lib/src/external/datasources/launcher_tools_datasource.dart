import 'package:platform_io/platform_io.dart';

import '../../domain/dto/entities/runners/runner_entity.dart';
import '../../domain/dto/entities/runners/runner_kind_enum.dart';
import '../../domain/dto/entities/runners/runner_location_enum.dart';

class LauncherToolsDatasource {
  const LauncherToolsDatasource(
    this.processes,
    this.files, {
    this.umuLauncherCommand = 'umu-run',
    this.wineCommand = 'wine',
  });

  final ProcessDatasource processes;
  final FileSystemDatasource files;
  final String umuLauncherCommand;
  final String wineCommand;

  Future<String?> findUmuLauncherVersion() async {
    final versionOutput = await _runIfInstalled(umuLauncherCommand, [
      '--version',
    ]);
    final versionPattern = RegExp(r'version (\S+)');

    return versionPattern.firstMatch(versionOutput ?? '')?.group(1);
  }

  Future<RunnerEntity?> findSystemWine() async {
    final versionOutput = await _runIfInstalled(wineCommand, ['--version']);
    final commandPath = await _runIfInstalled('which', [wineCommand]);

    if (versionOutput == null || commandPath == null) {
      return null;
    }

    final binaryFolder = files.parentOf(commandPath.trim());
    final versionWords = versionOutput.trim().split(' ');

    return RunnerEntity(
      name: 'Wine',
      folder: files.parentOf(binaryFolder),
      kind: RunnerKindEnum.wine,
      location: RunnerLocationEnum.system,
      version: versionWords.first.replaceFirst('wine-', ''),
    );
  }

  /// Runs [command], or returns null when it fails or isn't installed.
  ///
  /// QUIRK: `platform_io` throws when a command can't start, so the POSIX
  /// `command -v` checks first that [command] is installed.
  Future<String?> _runIfInstalled(
    String command,
    List<String> arguments,
  ) async {
    final lookupResult = await processes.run('sh', [
      '-c',
      r'command -v "$1"',
      'sh',
      command,
    ]);

    if (lookupResult.exitCode != 0) {
      return null;
    }

    final processResult = await processes.run(command, arguments);
    final hasSucceeded = processResult.exitCode == 0;

    return hasSucceeded ? processResult.stdout : null;
  }
}
