import 'package:flutter_test/flutter_test.dart';
import 'package:linux_gaming/src/external/datasources/login_start_datasource.dart';
import 'package:mocktail/mocktail.dart';
import 'package:platform_io/platform_io.dart';

class MockFileSystemDatasource extends Mock implements FileSystemDatasource {}

class MockHostPlatformDatasource extends Mock
    implements HostPlatformDatasource {}

void main() {
  late MockFileSystemDatasource files;
  late MockHostPlatformDatasource host;
  late LoginStartDatasource datasource;

  setUp(() {
    files = MockFileSystemDatasource();
    host = MockHostPlatformDatasource();
    datasource = LoginStartDatasource(files, host);

    when(() => files.join(any(), any())).thenAnswer(
      (call) => '${call.positionalArguments[0]}/${call.positionalArguments[1]}',
    );
    when(() => files.parentOf(any())).thenAnswer((call) {
      final path = call.positionalArguments[0] as String;

      return path.substring(0, path.lastIndexOf('/'));
    });
    when(() => files.absolute(any())).thenAnswer((call) {
      final path = call.positionalArguments[0] as String;

      return path.startsWith('/') ? path : '/opt/app/$path';
    });
    when(() => files.createFolder(any())).thenAnswer((_) async {});
    when(() => files.writeString(any(), any())).thenAnswer((_) async {});
    when(() => host.homeFolder).thenReturn('/home/player');
    when(() => host.environment).thenReturn(const {});
  });

  test(
    'given a home folder when finding the autostart file then it is in .config',
    () {
      expect(
        datasource.autostartFile,
        '/home/player/.config/autostart/linux_gaming.desktop',
      );
    },
  );

  test(
    'given the app runs from its bundle when writing the autostart file then it starts it in the background',
    () async {
      when(
        () => files.readString('/proc/self/cmdline'),
      ).thenAnswer((_) async => '/opt/app/linux_gaming\u0000');

      await datasource.writeAutostartFile(
        '/home/player/.config/autostart/x.desktop',
      );

      final writtenText =
          verify(
                () => files.writeString(
                  '/home/player/.config/autostart/x.desktop',
                  captureAny(),
                ),
              ).captured.single
              as String;

      expect(
        writtenText,
        contains('Exec="/opt/app/linux_gaming" --background'),
      );
    },
  );

  test(
    'given the app was started by name when reading its path then the name is kept',
    () async {
      when(
        () => files.readString('/proc/self/cmdline'),
      ).thenAnswer((_) async => 'linux_gaming\u0000--background\u0000');

      expect(await datasource.readExecutablePath(), 'linux_gaming');
    },
  );
}
