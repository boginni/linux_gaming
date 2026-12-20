import 'package:platform_io/platform_io.dart';

import '../../domain/dto/entities/android/android_environment_entity.dart';
import '../../domain/dto/entities/android/android_environment_kind_enum.dart';

class WaydroidDatasource {
  const WaydroidDatasource(
    this.processes, {
    this.waydroidCommand = 'waydroid',
    this.environmentId = 'waydroid',
    this.sessionWaitStep = const Duration(seconds: 2),
    this.sessionWaitLimit = const Duration(minutes: 2),
  });

  final ProcessDatasource processes;
  final String waydroidCommand;
  final String environmentId;
  final Duration sessionWaitStep;
  final Duration sessionWaitLimit;

  Future<bool> isInstalled() async {
    final statusOutput = await _runIfInstalled(['status']);

    return statusOutput != null;
  }

  /// Finds Waydroid, reading its API level through [processes] when running.
  ///
  /// QUIRK: Waydroid reads Android's properties only from a running session.
  Future<AndroidEnvironmentEntity?> findEnvironment() async {
    final statusOutput = await _runIfInstalled(['status']);

    if (statusOutput == null) {
      return null;
    }

    final sdkOutput = await _runIfInstalled([
      'prop',
      'get',
      'ro.build.version.sdk',
    ]);

    return AndroidEnvironmentEntity(
      id: environmentId,
      name: 'Waydroid',
      kind: AndroidEnvironmentKindEnum.waydroid,
      abis: const ['x86_64'],
      hasPlayStore: false,
      apiLevel: int.tryParse(sdkOutput?.trim() ?? ''),
    );
  }

  Future<void> installAndLaunch({
    required String apkPath,
    required String packageName,
  }) async {
    await _startSession();
    await _runOrThrow(['app', 'install', apkPath]);
    await _runOrThrow(['app', 'launch', packageName]);
  }

  Future<void> stopSession() async {
    if (await isSessionRunning()) {
      await _runOrThrow(['session', 'stop']);
    }
  }

  Future<void> showAndroidHomeScreen() async {
    final fullInterface = await processes.start(waydroidCommand, [
      'show-full-ui',
    ]);

    fullInterface.stdout.drain<void>().ignore();
    fullInterface.stderr.drain<void>().ignore();
  }

  Future<void> _startSession() async {
    if (await isSessionRunning()) {
      return;
    }

    final session = await processes.start(waydroidCommand, [
      'session',
      'start',
    ]);
    final giveUpAt = DateTime.now().add(sessionWaitLimit);

    session.stdout.drain<void>().ignore();
    session.stderr.drain<void>().ignore();

    while (DateTime.now().isBefore(giveUpAt)) {
      await Future<void>.delayed(sessionWaitStep);

      if (await isSessionRunning()) {
        return;
      }
    }

    throw LocalProcessException(
      waydroidCommand,
      const ['session', 'start'],
      'The session did not start in $sessionWaitLimit',
      1,
    );
  }

  Future<bool> isSessionRunning() async {
    final statusOutput = await _runIfInstalled(['status']) ?? '';
    final sessionPattern = RegExp(r'Session:\s*RUNNING');

    return sessionPattern.hasMatch(statusOutput);
  }

  Future<void> _runOrThrow(List<String> arguments) async {
    final processResult = await processes.run(waydroidCommand, arguments);

    if (processResult.exitCode != 0) {
      throw LocalProcessException(
        waydroidCommand,
        arguments,
        processResult.stderr,
        processResult.exitCode,
      );
    }
  }

  /// Runs [waydroidCommand], or returns null when it fails or isn't installed.
  ///
  /// QUIRK: `platform_io` throws when a command can't start, so the POSIX
  /// `command -v` checks first that it is installed.
  Future<String?> _runIfInstalled(List<String> arguments) async {
    final lookupResult = await processes.run('sh', [
      '-c',
      r'command -v "$1"',
      'sh',
      waydroidCommand,
    ]);

    if (lookupResult.exitCode != 0) {
      return null;
    }

    final processResult = await processes.run(waydroidCommand, arguments);
    final hasSucceeded = processResult.exitCode == 0;

    return hasSucceeded ? processResult.stdout : null;
  }
}
