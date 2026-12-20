import 'package:flutter_test/flutter_test.dart';
import 'package:linux_gaming/src/external/datasources/file_manager_datasource.dart';
import 'package:mocktail/mocktail.dart';
import 'package:platform_io/platform_io.dart';

class MockProcessDatasource extends Mock implements ProcessDatasource {}

class MockFileSystemDatasource extends Mock implements FileSystemDatasource {}

void main() {
  late MockProcessDatasource processes;
  late MockFileSystemDatasource files;
  late FileManagerDatasource datasource;

  setUp(() {
    processes = MockProcessDatasource();
    files = MockFileSystemDatasource();
    datasource = FileManagerDatasource(processes, files);

    when(() => files.parentOf(any())).thenAnswer((call) {
      final path = call.positionalArguments[0] as String;
      final parent = path.substring(0, path.lastIndexOf('/'));

      return parent.isEmpty ? '/' : parent;
    });
    when(() => files.fileExists(any())).thenReturn(false);
    when(() => files.folderExists(any())).thenReturn(false);
    when(() => files.folderExists('/')).thenReturn(true);
    when(() => files.folderExists('/games')).thenReturn(true);
  });

  test(
    'given a path not made yet then its nearest existing folder is shown',
    () async {
      when(() => processes.run('dbus-send', any())).thenAnswer(
        (_) async =>
            const ProcessResultEntity(exitCode: 0, stdout: '', stderr: ''),
      );

      await datasource.showInFiles('/games/prefixes/hollow-1');

      final dbusArguments =
          verify(
                () => processes.run('dbus-send', captureAny()),
              ).captured.single
              as List<String>;

      expect(dbusArguments, contains('array:string:file:///games'));
    },
  );

  test(
    'given a file manager without ShowItems then xdg-open opens the folder',
    () async {
      when(() => processes.run('dbus-send', any())).thenAnswer(
        (_) async =>
            const ProcessResultEntity(exitCode: 1, stdout: '', stderr: ''),
      );
      when(() => processes.run('xdg-open', any())).thenAnswer(
        (_) async =>
            const ProcessResultEntity(exitCode: 0, stdout: '', stderr: ''),
      );

      await datasource.showInFiles('/games');

      verify(() => processes.run('xdg-open', ['/games']));
    },
  );
}
