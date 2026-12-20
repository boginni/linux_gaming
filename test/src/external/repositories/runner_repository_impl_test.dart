import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:linux_gaming/src/domain/dto/entities/runners/found_runners_entity.dart';
import 'package:linux_gaming/src/domain/dto/entities/runners/runner_entity.dart';
import 'package:linux_gaming/src/domain/dto/entities/runners/runner_kind_enum.dart';
import 'package:linux_gaming/src/domain/dto/entities/runners/runner_location_enum.dart';
import 'package:linux_gaming/src/external/datasources/launcher_tools_datasource.dart';
import 'package:linux_gaming/src/external/datasources/runner_copy_datasource.dart';
import 'package:linux_gaming/src/external/datasources/runner_folders_datasource.dart';
import 'package:linux_gaming/src/external/datasources/saved_runners_datasource.dart';
import 'package:linux_gaming/src/external/dto/models/runner_search_folder_model.dart';
import 'package:linux_gaming/src/external/repositories/runner_repository_impl.dart';
import 'package:mocktail/mocktail.dart';
import 'package:platform_io/platform_io.dart';

class MockRunnerFoldersDatasource extends Mock
    implements RunnerFoldersDatasource {}

class MockLauncherToolsDatasource extends Mock
    implements LauncherToolsDatasource {}

class MockSavedRunnersDatasource extends Mock
    implements SavedRunnersDatasource {}

class MockRunnerCopyDatasource extends Mock implements RunnerCopyDatasource {}

class MockHostPlatformDatasource extends Mock
    implements HostPlatformDatasource {}

RunnerEntity steamProton(String name) => RunnerEntity(
  name: name,
  folder: '/steam/$name',
  kind: RunnerKindEnum.proton,
  location: RunnerLocationEnum.steam,
);

void main() {
  const nativeSteamFolder = RunnerSearchFolderModel(
    path: '/native',
    location: RunnerLocationEnum.steam,
  );
  const flatpakSteamFolder = RunnerSearchFolderModel(
    path: '/flatpak',
    location: RunnerLocationEnum.steam,
  );

  late MockRunnerFoldersDatasource foldersDatasource;
  late MockLauncherToolsDatasource launcherToolsDatasource;
  late MockHostPlatformDatasource host;
  late MockSavedRunnersDatasource savedDatasource;
  late MockRunnerCopyDatasource copyDatasource;
  late RunnerRepositoryImpl repository;

  setUpAll(() {
    registerFallbackValue(nativeSteamFolder);
    registerFallbackValue(const FoundRunnersEntity(runners: []));
  });

  setUp(() {
    foldersDatasource = MockRunnerFoldersDatasource();
    launcherToolsDatasource = MockLauncherToolsDatasource();
    host = MockHostPlatformDatasource();
    savedDatasource = MockSavedRunnersDatasource();
    copyDatasource = MockRunnerCopyDatasource();
    repository = RunnerRepositoryImpl(
      foldersDatasource,
      launcherToolsDatasource,
      savedDatasource,
      copyDatasource,
      host,
    );

    when(() => savedDatasource.saveRunners(any())).thenAnswer((_) async {});

    when(() => host.platform).thenReturn(HostPlatformEnum.linux);
    when(
      () => foldersDatasource.searchFolders(),
    ).thenReturn(const [nativeSteamFolder, flatpakSteamFolder]);
    when(
      () => foldersDatasource.findRunnersIn(any()),
    ).thenAnswer((_) async => const []);
    when(
      () => launcherToolsDatasource.findSystemWine(),
    ).thenAnswer((_) async => null);
    when(
      () => launcherToolsDatasource.findUmuLauncherVersion(),
    ).thenAnswer((_) async => '1.4.4');
  });

  test(
    'given the web when finding runners then it fails as an unsupported platform',
    () async {
      when(() => host.platform).thenReturn(HostPlatformEnum.web);

      final result = await repository.findRunners();

      expect(result.failure, isA<UnsupportedPlatformFailure>());
    },
  );

  test(
    'given Proton builds when finding runners then the newest comes first',
    () async {
      when(() => foldersDatasource.findRunnersIn(nativeSteamFolder)).thenAnswer(
        (_) async => [
          steamProton('GE-Proton11-9'),
          steamProton('GE-Proton11-18'),
        ],
      );

      final result = await repository.findRunners();

      expect(
        result.success.runners.map((runner) => runner.name),
        ['GE-Proton11-18', 'GE-Proton11-9'],
      );
      expect(result.success.umuLauncherVersion, '1.4.4');
    },
  );

  test(
    'given the same build in native and Flatpak Steam when finding runners then it is listed once',
    () async {
      when(
        () => foldersDatasource.findRunnersIn(any()),
      ).thenAnswer((_) async => [steamProton('GE-Proton11-18')]);

      final result = await repository.findRunners();

      expect(result.success.runners, hasLength(1));
    },
  );

  test(
    'given system Wine when finding runners then it comes after the folders',
    () async {
      const systemWine = RunnerEntity(
        name: 'Wine',
        folder: '/usr',
        kind: RunnerKindEnum.wine,
        location: RunnerLocationEnum.system,
        version: '10.0',
      );

      when(
        () => foldersDatasource.findRunnersIn(nativeSteamFolder),
      ).thenAnswer((_) async => [steamProton('GE-Proton11-18')]);
      when(
        () => launcherToolsDatasource.findSystemWine(),
      ).thenAnswer((_) async => systemWine);

      final result = await repository.findRunners();

      expect(result.success.runners.last, same(systemWine));
    },
  );

  test(
    'given a folder that cannot be read when finding runners then it fails',
    () async {
      when(
        () => foldersDatasource.findRunnersIn(any()),
      ).thenThrow(const LocalFileException('denied', path: '/native'));

      final result = await repository.findRunners();

      expect(result.isFailure, isTrue);
    },
  );

  test(
    'given runners are found then the search is saved for the next start',
    () async {
      await repository.findRunners();

      verify(() => savedDatasource.saveRunners(any())).called(1);
    },
  );

  test(
    'given a Steam runner copied to the app folder then runners are found again',
    () async {
      when(
        () => copyDatasource.copyRunner('/steam/GE-Proton11-18'),
      ).thenAnswer((_) async => '/app/runners/GE-Proton11-18');

      final result = await repository.copyRunnerToAppFolder(
        steamProton('GE-Proton11-18'),
      );

      expect(result.isSuccess, isTrue);
      verify(() => foldersDatasource.searchFolders()).called(1);
    },
  );
}
