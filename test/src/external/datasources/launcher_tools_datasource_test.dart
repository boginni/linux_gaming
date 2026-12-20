import 'package:flutter_test/flutter_test.dart';
import 'package:linux_gaming/src/domain/dto/entities/runners/runner_location_enum.dart';
import 'package:linux_gaming/src/external/datasources/launcher_tools_datasource.dart';
import 'package:mocktail/mocktail.dart';
import 'package:platform_io/platform_io.dart';

class MockProcessDatasource extends Mock implements ProcessDatasource {}

class MockFileSystemDatasource extends Mock implements FileSystemDatasource {}

ProcessResultEntity succeededWith(String output) =>
    ProcessResultEntity(exitCode: 0, stdout: output, stderr: '');

void main() {
  late MockProcessDatasource processes;
  late MockFileSystemDatasource files;
  late LauncherToolsDatasource datasource;

  setUp(() {
    processes = MockProcessDatasource();
    files = MockFileSystemDatasource();
    datasource = LauncherToolsDatasource(processes, files);

    when(() => files.parentOf(any())).thenAnswer((call) {
      final path = call.positionalArguments[0] as String;

      return path.substring(0, path.lastIndexOf('/'));
    });
    when(
      () => processes.run('sh', any()),
    ).thenAnswer((_) async => succeededWith('/usr/bin/found\n'));
  });

  test(
    'given umu-run is installed when finding its version then the version is read from its output',
    () async {
      when(() => processes.run('umu-run', ['--version'])).thenAnswer(
        (_) async => succeededWith(
          'umu-launcher version 1.4.4 (3.14.4 (main, Aug 20 2026))\n',
        ),
      );

      expect(await datasource.findUmuLauncherVersion(), '1.4.4');
    },
  );

  test(
    'given umu-run is not installed when finding its version then there is none',
    () async {
      when(
        () => processes.run('sh', any(that: contains('umu-run'))),
      ).thenAnswer(
        (_) async =>
            const ProcessResultEntity(exitCode: 1, stdout: '', stderr: ''),
      );

      expect(await datasource.findUmuLauncherVersion(), isNull);
    },
  );

  test(
    'given system Wine when finding it then it is a system runner with its version',
    () async {
      when(
        () => processes.run('wine', ['--version']),
      ).thenAnswer(
        (_) async => succeededWith('wine-10.0 (Ubuntu 10.0~repack)\n'),
      );
      when(
        () => processes.run('which', ['wine']),
      ).thenAnswer((_) async => succeededWith('/usr/bin/wine\n'));

      final systemWine = await datasource.findSystemWine();

      expect(systemWine?.version, '10.0');
      expect(systemWine?.folder, '/usr');
      expect(systemWine?.location, RunnerLocationEnum.system);
    },
  );

  test('given Wine fails when finding it then there is none', () async {
    when(() => processes.run('wine', ['--version'])).thenAnswer(
      (_) async =>
          const ProcessResultEntity(exitCode: 1, stdout: '', stderr: 'broken'),
    );
    when(
      () => processes.run('which', ['wine']),
    ).thenAnswer((_) async => succeededWith('/usr/bin/wine\n'));

    expect(await datasource.findSystemWine(), isNull);
  });

  test(
    'given umu-run is not installed then it is never started',
    () async {
      when(
        () => processes.run('sh', any(that: contains('umu-run'))),
      ).thenAnswer(
        (_) async =>
            const ProcessResultEntity(exitCode: 1, stdout: '', stderr: ''),
      );

      await datasource.findUmuLauncherVersion();

      verifyNever(() => processes.run('umu-run', any()));
    },
  );
}
