import 'package:flutter_test/flutter_test.dart';
import 'package:linux_gaming/src/domain/dto/entities/library/copy_progress_entity.dart';
import 'package:linux_gaming/src/domain/failures/game_folder_already_exists_failure.dart';
import 'package:linux_gaming/src/external/datasources/game_folder_datasource.dart';
import 'package:linux_gaming/src/external/dto/models/folder_file_model.dart';
import 'package:mocktail/mocktail.dart';
import 'package:platform_io/platform_io.dart';

class MockFileSystemDatasource extends Mock implements FileSystemDatasource {}

class MockBackgroundWorkDatasource extends Mock
    implements BackgroundWorkDatasource {}

void main() {
  const folderFiles = [
    FolderFileModel(path: '/downloads/Hollow/Game.exe', byteCount: 30),
    FolderFileModel(path: '/downloads/Hollow/data/level.pak', byteCount: 70),
  ];

  late MockFileSystemDatasource files;
  late GameFolderDatasource datasource;
  late List<CopyProgressEntity> progressSeen;

  setUp(() {
    files = MockFileSystemDatasource();
    datasource = GameFolderDatasource(files, MockBackgroundWorkDatasource());
    progressSeen = [];

    when(() => files.folderExists(any())).thenReturn(false);
    when(() => files.fileExists(any())).thenReturn(false);
    when(() => files.parentOf(any())).thenAnswer((call) {
      final path = call.positionalArguments[0] as String;

      return path.substring(0, path.lastIndexOf('/'));
    });
    when(() => files.createFolder(any())).thenAnswer((_) async {});
    when(() => files.copyFile(any(), any())).thenAnswer((_) async {});
    when(() => files.deleteFolder(any())).thenAnswer((_) async {});
  });

  test(
    'given a game folder when copying it then every file lands in the same place inside the copy',
    () async {
      await datasource.copyFolder(
        '/downloads/Hollow',
        '/games/Hollow',
        folderFiles,
        onProgress: progressSeen.add,
      );

      verify(
        () => files.copyFile(
          '/downloads/Hollow/data/level.pak',
          '/games/Hollow/data/level.pak',
        ),
      );
      expect(progressSeen.map((progress) => progress.copiedBytes), [30, 100]);
      verifyNever(() => files.deleteFile(any()));
    },
  );

  test(
    'given the target folder already exists when copying then nothing is copied',
    () async {
      when(() => files.folderExists('/games/Hollow')).thenReturn(true);

      await expectLater(
        datasource.copyFolder(
          '/downloads/Hollow',
          '/games/Hollow',
          folderFiles,
          onProgress: progressSeen.add,
        ),
        throwsA(isA<GameFolderAlreadyExistsFailure>()),
      );

      verifyNever(() => files.copyFile(any(), any()));
      verifyNever(() => files.deleteFolder(any()));
    },
  );

  test(
    'given a copy that fails halfway then the half copy is deleted and the original kept',
    () async {
      when(
        () => files.copyFile('/downloads/Hollow/data/level.pak', any()),
      ).thenThrow(const LocalFileException('disk full'));
      when(() => files.folderExists('/games/Hollow')).thenReturn(false);

      final copy = datasource.copyFolder(
        '/downloads/Hollow',
        '/games/Hollow',
        folderFiles,
        onProgress: (progress) {
          when(() => files.folderExists('/games/Hollow')).thenReturn(true);
        },
      );

      await expectLater(copy, throwsA(isA<LocalFileException>()));
      verify(() => files.deleteFolder('/games/Hollow'));
      verifyNever(() => files.deleteFolder('/downloads/Hollow'));
    },
  );
}
