import 'package:flutter_test/flutter_test.dart';
import 'package:linux_gaming/src/domain/dto/entities/library/copy_progress_entity.dart';
import 'package:linux_gaming/src/domain/dto/entities/library/game_file_kind_enum.dart';
import 'package:linux_gaming/src/domain/dto/params/setup/copy_game_folder_params_entity.dart';
import 'package:linux_gaming/src/domain/failures/game_file_not_found_failure.dart';
import 'package:linux_gaming/src/domain/failures/unsupported_game_file_failure.dart';
import 'package:linux_gaming/src/external/datasources/apk_info_datasource.dart';
import 'package:linux_gaming/src/external/datasources/app_folders_datasource.dart';
import 'package:linux_gaming/src/external/datasources/game_file_datasource.dart';
import 'package:linux_gaming/src/external/datasources/game_folder_datasource.dart';
import 'package:linux_gaming/src/external/datasources/game_icon_datasource.dart';
import 'package:linux_gaming/src/external/dto/models/folder_file_model.dart';
import 'package:linux_gaming/src/external/repositories/game_file_repository_impl.dart';
import 'package:mocktail/mocktail.dart';

class MockGameFileDatasource extends Mock implements GameFileDatasource {}

class MockGameIconDatasource extends Mock implements GameIconDatasource {}

class MockGameFolderDatasource extends Mock implements GameFolderDatasource {}

class MockAppFoldersDatasource extends Mock implements AppFoldersDatasource {}

class MockApkInfoDatasource extends Mock implements ApkInfoDatasource {}

void main() {
  late MockGameFileDatasource datasource;
  late MockGameFolderDatasource folderDatasource;
  late GameFileRepositoryImpl repository;

  setUp(() {
    datasource = MockGameFileDatasource();
    folderDatasource = MockGameFolderDatasource();
    repository = GameFileRepositoryImpl(
      datasource,
      MockGameIconDatasource(),
      folderDatasource,
      MockAppFoldersDatasource(),
      MockApkInfoDatasource(),
    );

    when(() => datasource.fileExists(any())).thenReturn(true);
    when(() => datasource.byteCountOf(any())).thenReturn(1024);
  });

  test(
    'given an .exe when reading it then it is a Windows game named after the file',
    () async {
      final result = await repository.readGameFile('/games/Hollow/Game.EXE');

      expect(result.success.kind, GameFileKindEnum.windows);
      expect(result.success.name, 'Game');
      expect(result.success.folder, '/games/Hollow');
    },
  );

  test('given an .apk when reading it then it is an Android app', () async {
    final result = await repository.readGameFile('/apps/puzzle.apk');

    expect(result.success.kind, GameFileKindEnum.android);
  });

  test('given another kind of file when reading it then it fails', () async {
    final result = await repository.readGameFile('/music/song.mp3');

    expect(result.failure, isA<UnsupportedGameFileFailure>());
  });

  test('given a missing file when reading it then it fails', () async {
    when(() => datasource.fileExists('/games/gone.exe')).thenReturn(false);

    final result = await repository.readGameFile('/games/gone.exe');

    expect(result.failure, isA<GameFileNotFoundFailure>());
  });

  test(
    'given the picker is cancelled when picking then there is no file',
    () async {
      when(
        () => datasource.pickGamePath(typeLabel: any(named: 'typeLabel')),
      ).thenAnswer((_) async => null);

      final result = await repository.pickGameFile(typeLabel: 'Games');

      expect(result.success, isNull);
    },
  );

  test(
    'given a game copied to the games folder then its new path is in the copy',
    () async {
      const folderFiles = [
        FolderFileModel(path: '/downloads/Hollow/Game.exe', byteCount: 10),
      ];
      final progressSeen = <CopyProgressEntity>[];

      when(
        () => folderDatasource.copiedFolderOf(
          '/downloads/Hollow',
          '/home/me/Games',
        ),
      ).thenReturn('/home/me/Games/Hollow');
      when(
        () => folderDatasource.readFolderFiles('/downloads/Hollow'),
      ).thenAnswer((_) async => folderFiles);
      when(
        () => folderDatasource.copyFolder(
          '/downloads/Hollow',
          '/home/me/Games/Hollow',
          folderFiles,
          onProgress: any(named: 'onProgress'),
        ),
      ).thenAnswer((call) async {
        final onProgress =
            call.namedArguments[#onProgress]
                as void Function(CopyProgressEntity progress);

        onProgress(const CopyProgressEntity(copiedBytes: 10, totalBytes: 10));
      });

      final result = await repository.copyGameFolder(
        const CopyGameFolderParamsEntity(
          gameFilePath: '/downloads/Hollow/Game.exe',
          gamesFolder: '/home/me/Games',
        ),
        onProgress: progressSeen.add,
      );

      expect(result.success, '/home/me/Games/Hollow/Game.exe');
      expect(progressSeen.single.copiedBytes, 10);
    },
  );
}
