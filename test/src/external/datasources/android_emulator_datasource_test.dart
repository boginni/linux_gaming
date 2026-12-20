import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:linux_gaming/src/external/datasources/android_emulator_datasource.dart';
import 'package:linux_gaming/src/external/datasources/android_sdk_datasource.dart';
import 'package:mocktail/mocktail.dart';
import 'package:platform_io/platform_io.dart';

class MockProcessDatasource extends Mock implements ProcessDatasource {}

class MockAndroidSdkDatasource extends Mock implements AndroidSdkDatasource {}

void main() {
  late MockProcessDatasource processes;
  late AndroidEmulatorDatasource datasource;

  setUp(() {
    processes = MockProcessDatasource();

    final sdk = MockAndroidSdkDatasource();

    datasource = AndroidEmulatorDatasource(
      processes,
      sdk,
      waitStep: Duration.zero,
    );

    when(() => sdk.adbBinary).thenReturn('/sdk/adb');
    when(() => sdk.emulatorBinary).thenReturn('/sdk/emulator');
    when(() => processes.run(any(), any())).thenAnswer(
      (_) async =>
          const ProcessResultEntity(exitCode: 0, stdout: '', stderr: ''),
    );
  });

  test(
    'given a device name with a dot when force stopping then only that device is matched',
    () async {
      await datasource.forceStopDevice('Pixel_7.1');

      verify(
        () => processes.run('pkill', [
          '-KILL',
          '-f',
          '--',
          r'-avd Pixel_7\.1( |$)',
        ]),
      );
    },
  );

  test(
    'given the emulator closes while starting when starting then there is no device',
    () async {
      when(
        () => processes.start('/sdk/emulator', any()),
      ).thenAnswer(
        (_) async => StartedProcessEntity(
          stdout: const Stream.empty(),
          stderr: const Stream.empty(),
          stdin: StreamController<List<int>>(),
          exitCode: Future.value(-9),
          kill: () => true,
        ),
      );

      expect(await datasource.startDevice('Medium_Phone'), isNull);
    },
  );
}
