import 'package:flutter_test/flutter_test.dart';
import 'package:linux_gaming/src/domain/dto/entities/runners/runner_kind_enum.dart';
import 'package:linux_gaming/src/domain/dto/entities/runners/runner_location_enum.dart';
import 'package:linux_gaming/src/external/datasources/runner_folders_datasource.dart';
import 'package:linux_gaming/src/external/dto/models/runner_search_folder_model.dart';
import 'package:mocktail/mocktail.dart';
import 'package:platform_io/platform_io.dart';

class MockFileSystemDatasource extends Mock implements FileSystemDatasource {}

class MockHostPlatformDatasource extends Mock
    implements HostPlatformDatasource {}

void main() {
  late MockFileSystemDatasource files;
  late MockHostPlatformDatasource host;
  late RunnerFoldersDatasource datasource;

  setUp(() {
    files = MockFileSystemDatasource();
    host = MockHostPlatformDatasource();
    datasource = RunnerFoldersDatasource(files, host);

    when(() => files.join(any(), any())).thenAnswer(
      (call) => '${call.positionalArguments[0]}/${call.positionalArguments[1]}',
    );
    when(() => files.parentOf(any())).thenAnswer((call) {
      final path = call.positionalArguments[0] as String;

      return path.substring(0, path.lastIndexOf('/'));
    });
    when(() => files.fileExists(any())).thenReturn(false);
    when(() => files.folderExists(any())).thenReturn(false);
    when(() => host.environment).thenReturn(const {});
  });

  test(
    'given no home folder when listing search folders then there are none',
    () {
      when(() => host.homeFolder).thenReturn(null);

      expect(datasource.searchFolders(), isEmpty);
    },
  );

  test(
    'given a home folder when listing search folders then the app folder comes first, then Steam',
    () {
      when(() => host.homeFolder).thenReturn('/home/player');

      final searchFolders = datasource.searchFolders();

      expect(
        searchFolders.first.path,
        '/home/player/.local/share/linux_gaming/runners',
      );
      expect(searchFolders.first.location, RunnerLocationEnum.appFolder);
      expect(
        searchFolders.map((searchFolder) => searchFolder.path),
        contains('/home/player/.local/share/Steam/compatibilitytools.d'),
      );
    },
  );

  test(
    'given XDG_DATA_HOME when listing search folders then the app folder is in it',
    () {
      when(() => host.homeFolder).thenReturn('/home/player');
      when(() => host.environment).thenReturn(const {'XDG_DATA_HOME': '/data'});

      expect(
        datasource.searchFolders().first.path,
        '/data/linux_gaming/runners',
      );
    },
  );

  test(
    'given a missing folder when finding runners then there are none',
    () async {
      const searchFolder = RunnerSearchFolderModel(
        path: '/missing',
        location: RunnerLocationEnum.steam,
      );

      expect(await datasource.findRunnersIn(searchFolder), isEmpty);
    },
  );

  test(
    'given a Proton build, a Wine build and a runtime when finding runners then only the builds are found',
    () async {
      const searchFolder = RunnerSearchFolderModel(
        path: '/tools',
        location: RunnerLocationEnum.steam,
      );

      when(() => files.folderExists('/tools')).thenReturn(true);
      when(() => files.listFolder('/tools')).thenReturn([
        '/tools/GE-Proton11-18-x86_64',
        '/tools/wine-ge-8-26',
        '/tools/steamrt3',
      ]);
      when(
        () => files.fileExists('/tools/GE-Proton11-18-x86_64/proton'),
      ).thenReturn(true);
      when(
        () => files.fileExists('/tools/GE-Proton11-18-x86_64/version'),
      ).thenReturn(true);
      when(
        () => files.readString('/tools/GE-Proton11-18-x86_64/version'),
      ).thenAnswer((_) async => '1797068508 GE-Proton11-18\n');
      when(
        () => files.fileExists('/tools/wine-ge-8-26/bin/wine'),
      ).thenReturn(true);

      final runners = await datasource.findRunnersIn(searchFolder);

      expect(runners, hasLength(2));
      expect(runners.first.name, 'GE-Proton11-18-x86_64');
      expect(runners.first.kind, RunnerKindEnum.proton);
      expect(runners.first.version, 'GE-Proton11-18');
      expect(runners.last.name, 'wine-ge-8-26');
      expect(runners.last.kind, RunnerKindEnum.wine);
      expect(runners.last.version, isNull);
    },
  );
}
