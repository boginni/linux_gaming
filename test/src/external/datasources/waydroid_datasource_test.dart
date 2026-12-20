import 'package:flutter_test/flutter_test.dart';
import 'package:linux_gaming/src/domain/dto/entities/android/android_environment_kind_enum.dart';
import 'package:linux_gaming/src/external/datasources/waydroid_datasource.dart';
import 'package:mocktail/mocktail.dart';
import 'package:platform_io/platform_io.dart';

class MockProcessDatasource extends Mock implements ProcessDatasource {}

void main() {
  late MockProcessDatasource processes;
  late WaydroidDatasource datasource;

  setUp(() {
    processes = MockProcessDatasource();
    datasource = WaydroidDatasource(processes);

    when(() => processes.run('sh', any())).thenAnswer(
      (_) async => const ProcessResultEntity(
        exitCode: 0,
        stdout: '/usr/bin/waydroid\n',
        stderr: '',
      ),
    );
  });

  test(
    'given Waydroid is not installed when finding it then there is none',
    () async {
      when(() => processes.run('sh', any())).thenAnswer(
        (_) async =>
            const ProcessResultEntity(exitCode: 1, stdout: '', stderr: ''),
      );

      expect(await datasource.findEnvironment(), isNull);
    },
  );

  test(
    'given a running Waydroid session then its API level is read',
    () async {
      when(() => processes.run('waydroid', ['status'])).thenAnswer(
        (_) async => const ProcessResultEntity(
          exitCode: 0,
          stdout: 'Session:\tRUNNING\n',
          stderr: '',
        ),
      );
      when(
        () =>
            processes.run('waydroid', ['prop', 'get', 'ro.build.version.sdk']),
      ).thenAnswer(
        (_) async =>
            const ProcessResultEntity(exitCode: 0, stdout: '30\n', stderr: ''),
      );

      final waydroid = await datasource.findEnvironment();

      expect(waydroid?.kind, AndroidEnvironmentKindEnum.waydroid);
      expect(waydroid?.apiLevel, 30);
    },
  );
}
