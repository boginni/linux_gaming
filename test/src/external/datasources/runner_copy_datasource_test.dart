import 'package:flutter_test/flutter_test.dart';
import 'package:linux_gaming/src/domain/failures/not_a_runner_copy_failure.dart';
import 'package:linux_gaming/src/domain/failures/runner_already_copied_failure.dart';
import 'package:linux_gaming/src/external/datasources/app_folders_datasource.dart';
import 'package:linux_gaming/src/external/datasources/runner_copy_datasource.dart';
import 'package:mocktail/mocktail.dart';
import 'package:platform_io/platform_io.dart';

class MockProcessDatasource extends Mock implements ProcessDatasource {}

class MockFileSystemDatasource extends Mock implements FileSystemDatasource {}

class MockAppFoldersDatasource extends Mock implements AppFoldersDatasource {}

void main() {
  const runnersFolder = '/data/linux_gaming/runners';
  const steamRunner = '/steam/compatibilitytools.d/GE-Proton11-18';

  late MockProcessDatasource processes;
  late MockFileSystemDatasource files;
  late RunnerCopyDatasource datasource;

  setUp(() {
    processes = MockProcessDatasource();
    files = MockFileSystemDatasource();

    final appFolders = MockAppFoldersDatasource();

    datasource = RunnerCopyDatasource(processes, files, appFolders);

    when(() => appFolders.runnersFolder).thenReturn(runnersFolder);
    when(() => files.join(any(), any())).thenAnswer(
      (call) => '${call.positionalArguments[0]}/${call.positionalArguments[1]}',
    );
    when(() => files.folderExists(any())).thenReturn(false);
    when(() => files.createFolder(any())).thenAnswer((_) async {});
    when(() => files.rename(any(), any())).thenAnswer((_) async {});
    when(() => files.deleteFolder(any())).thenAnswer((_) async {});
  });

  test(
    'given a Steam runner when copying it then cp keeps its links and the copy is renamed once whole',
    () async {
      when(() => processes.run('cp', any())).thenAnswer(
        (_) async =>
            const ProcessResultEntity(exitCode: 0, stdout: '', stderr: ''),
      );

      final copiedFolder = await datasource.copyRunner(steamRunner);

      expect(copiedFolder, '$runnersFolder/GE-Proton11-18');
      verify(
        () => processes.run('cp', [
          '-a',
          '--',
          steamRunner,
          '$runnersFolder/GE-Proton11-18.partial',
        ]),
      );
      verify(
        () => files.rename(
          '$runnersFolder/GE-Proton11-18.partial',
          '$runnersFolder/GE-Proton11-18',
        ),
      );
      verifyNever(() => files.deleteFolder(steamRunner));
    },
  );

  test('given a failed copy then the partial copy is deleted', () async {
    var hasPartialCopy = false;

    when(
      () => files.folderExists('$runnersFolder/GE-Proton11-18.partial'),
    ).thenAnswer((_) => hasPartialCopy);
    when(() => processes.run('cp', any())).thenAnswer((_) async {
      hasPartialCopy = true;

      return const ProcessResultEntity(
        exitCode: 1,
        stdout: '',
        stderr: 'No space left on device',
      );
    });

    await expectLater(
      datasource.copyRunner(steamRunner),
      throwsA(isA<LocalProcessException>()),
    );
    verify(() => files.deleteFolder('$runnersFolder/GE-Proton11-18.partial'));
    verifyNever(() => files.rename(any(), any()));
  });

  test('given a runner already copied then it is not copied again', () async {
    when(
      () => files.folderExists('$runnersFolder/GE-Proton11-18'),
    ).thenReturn(true);

    await expectLater(
      datasource.copyRunner(steamRunner),
      throwsA(isA<RunnerAlreadyCopiedFailure>()),
    );
    verifyNever(() => processes.run(any(), any()));
  });

  test(
    'given a runner outside the app folder when removing it then nothing is deleted',
    () async {
      await expectLater(
        datasource.deleteRunnerCopy(steamRunner),
        throwsA(isA<NotARunnerCopyFailure>()),
      );
      verifyNever(() => files.deleteFolder(any()));
    },
  );

  test(
    'given a copy in the app folder when removing it then it is deleted',
    () async {
      await datasource.deleteRunnerCopy('$runnersFolder/GE-Proton11-18');

      verify(() => files.deleteFolder('$runnersFolder/GE-Proton11-18'));
    },
  );
}
