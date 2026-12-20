import 'package:platform_io/platform_io.dart';

import '../../domain/dto/entities/android/emulator_launch_options_entity.dart';
import '../dto/models/emulator_launch_options_model.dart';
import 'android_sdk_datasource.dart';

class AndroidEmulatorDatasource {
  const AndroidEmulatorDatasource(
    this.processes,
    this.sdk, {
    this.waitStep = const Duration(seconds: 2),
    this.bootWaitLimit = const Duration(minutes: 3),
    this.stopWaitLimit = const Duration(seconds: 30),
  });

  final ProcessDatasource processes;
  final AndroidSdkDatasource sdk;
  final Duration waitStep;
  final Duration bootWaitLimit;
  final Duration stopWaitLimit;

  /// Starts [deviceName] if it is off, then installs and opens the app.
  ///
  /// QUIRK: `adb` names running emulators by port (`emulator-5554`); only
  /// `adb emu avd name` tells which device each one is.
  Future<void> installAndLaunch({
    required String deviceName,
    required String apkPath,
    required String packageName,
    EmulatorLaunchOptionsEntity launchOptions =
        const EmulatorLaunchOptionsEntity(),
  }) async {
    final adbBinary = _requiredBinary(sdk.adbBinary, 'adb');
    final serial = await startDevice(deviceName, launchOptions: launchOptions);

    if (serial == null) {
      throw LocalProcessException(
        adbBinary,
        const ['devices'],
        '$deviceName closed before Android finished starting',
        1,
      );
    }

    await _runOrThrow(adbBinary, ['-s', serial, 'install', '-r', apkPath]);
    await _runOrThrow(adbBinary, [
      '-s',
      serial,
      'shell',
      'monkey',
      '-p',
      packageName,
      '-c',
      'android.intent.category.LAUNCHER',
      '1',
    ]);
  }

  /// Starts [deviceName] unless it is on, and waits until Android has booted.
  ///
  /// Returns null when [deviceName] closes before booting, as a stop does.
  Future<String?> startDevice(
    String deviceName, {
    EmulatorLaunchOptionsEntity launchOptions =
        const EmulatorLaunchOptionsEntity(),
  }) async {
    final adbBinary = _requiredBinary(sdk.adbBinary, 'adb');
    final serial =
        await _findRunningSerial(adbBinary, deviceName) ??
        await _startEmulatorProcess(adbBinary, deviceName, launchOptions);

    if (serial == null) {
      return null;
    }

    final hasBooted = await _waitForBoot(adbBinary, serial, deviceName);

    return hasBooted ? serial : null;
  }

  Future<void> stopDevice(String deviceName) async {
    final adbBinary = _requiredBinary(sdk.adbBinary, 'adb');
    final serial = await _findRunningSerial(adbBinary, deviceName);

    if (serial == null) {
      return;
    }

    await processes.run(adbBinary, ['-s', serial, 'emu', 'kill']);
    await _waitUntilClosed(adbBinary, deviceName);
  }

  /// Kills [deviceName]'s emulator at once, as closing it from the system does.
  ///
  /// QUIRK: the emulator runs as a `qemu-system-*` process whose arguments
  /// hold `-avd <name>`, so `pkill -f` finds it even before `adb` sees it.
  Future<void> forceStopDevice(String deviceName) async {
    final escapedName = RegExp.escape(deviceName);

    await processes.run('pkill', [
      '-KILL',
      '-f',
      '--',
      '-avd $escapedName( |\$)',
    ]);
  }

  Future<void> _waitUntilClosed(String adbBinary, String deviceName) async {
    final giveUpAt = DateTime.now().add(stopWaitLimit);

    while (DateTime.now().isBefore(giveUpAt)) {
      if (await _findRunningSerial(adbBinary, deviceName) == null) {
        return;
      }

      await Future<void>.delayed(waitStep);
    }
  }

  Future<String?> _startEmulatorProcess(
    String adbBinary,
    String deviceName,
    EmulatorLaunchOptionsEntity launchOptions,
  ) async {
    final emulatorBinary = _requiredBinary(sdk.emulatorBinary, 'emulator');
    final emulator = await processes.start(emulatorBinary, [
      '-avd',
      deviceName,
      ...EmulatorLaunchOptionsModel(launchOptions).emulatorArguments,
    ]);
    final giveUpAt = DateTime.now().add(bootWaitLimit);
    var hasEmulatorClosed = false;

    emulator.stdout.drain<void>().ignore();
    emulator.stderr.drain<void>().ignore();
    emulator.exitCode.then((exitCode) => hasEmulatorClosed = true).ignore();

    while (DateTime.now().isBefore(giveUpAt)) {
      await Future<void>.delayed(waitStep);

      if (hasEmulatorClosed) {
        return null;
      }

      final serial = await _findRunningSerial(adbBinary, deviceName);

      if (serial != null) {
        return serial;
      }
    }

    throw LocalProcessException(
      emulatorBinary,
      ['-avd', deviceName],
      'The emulator did not start in $bootWaitLimit',
      1,
    );
  }

  Future<Set<String>> findRunningDeviceNames() async {
    final adbBinary = sdk.adbBinary;

    if (adbBinary == null) {
      return const {};
    }

    final devicesResult = await processes.run(adbBinary, ['devices']);
    final serialPattern = RegExp(r'^(emulator-\d+)\s', multiLine: true);
    final runningNames = <String>{};

    for (final match in serialPattern.allMatches(devicesResult.stdout)) {
      final nameResult = await processes.run(adbBinary, [
        '-s',
        match.group(1) ?? '',
        'emu',
        'avd',
        'name',
      ]);

      runningNames.add(nameResult.stdout.trim().split('\n').first.trim());
    }

    return runningNames;
  }

  Future<String?> _findRunningSerial(
    String adbBinary,
    String deviceName,
  ) async {
    final devicesResult = await processes.run(adbBinary, ['devices']);
    final serialPattern = RegExp(r'^(emulator-\d+)\s', multiLine: true);
    final serials = serialPattern
        .allMatches(devicesResult.stdout)
        .map((match) => match.group(1) ?? '');

    for (final serial in serials) {
      final nameResult = await processes.run(adbBinary, [
        '-s',
        serial,
        'emu',
        'avd',
        'name',
      ]);
      final runningName = nameResult.stdout.trim().split('\n').first.trim();

      if (runningName == deviceName) {
        return serial;
      }
    }

    return null;
  }

  Future<bool> _waitForBoot(
    String adbBinary,
    String serial,
    String deviceName,
  ) async {
    final giveUpAt = DateTime.now().add(bootWaitLimit);

    while (DateTime.now().isBefore(giveUpAt)) {
      final bootResult = await processes.run(adbBinary, [
        '-s',
        serial,
        'shell',
        'getprop',
        'sys.boot_completed',
      ]);

      if (bootResult.stdout.trim() == '1') {
        return true;
      }

      final hasDeviceClosed =
          bootResult.exitCode != 0 &&
          await _findRunningSerial(adbBinary, deviceName) == null;

      if (hasDeviceClosed) {
        return false;
      }

      await Future<void>.delayed(waitStep);
    }

    throw LocalProcessException(
      adbBinary,
      ['-s', serial, 'shell', 'getprop', 'sys.boot_completed'],
      'Android did not finish starting in $bootWaitLimit',
      1,
    );
  }

  Future<void> _runOrThrow(String command, List<String> arguments) async {
    final processResult = await processes.run(command, arguments);

    if (processResult.exitCode != 0) {
      throw LocalProcessException(
        command,
        arguments,
        '${processResult.stdout}${processResult.stderr}',
        processResult.exitCode,
      );
    }
  }

  String _requiredBinary(String? binary, String binaryName) {
    if (binary == null) {
      throw LocalProcessException(
        binaryName,
        const [],
        'The Android SDK has no $binaryName',
        0,
      );
    }

    return binary;
  }
}
