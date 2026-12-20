import 'package:flutter_test/flutter_test.dart';
import 'package:linux_gaming/src/domain/dto/entities/library/game_file_kind_enum.dart';
import 'package:linux_gaming/src/domain/dto/entities/library/library_game_entity.dart';
import 'package:linux_gaming/src/external/datasources/library_datasource.dart';
import 'package:mocktail/mocktail.dart';
import 'package:platform_io/platform_io.dart';
import 'package:shared_preferences/shared_preferences.dart';

class MockSharedPreferencesAsync extends Mock
    implements SharedPreferencesAsync {}

class MockFileSystemDatasource extends Mock implements FileSystemDatasource {}

void main() {
  late MockSharedPreferencesAsync preferences;
  late LibraryDatasource datasource;
  String? savedLibrary;

  setUp(() {
    preferences = MockSharedPreferencesAsync();
    datasource = LibraryDatasource(preferences, MockFileSystemDatasource());
    savedLibrary = null;

    when(() => preferences.setString('library', any())).thenAnswer((
      call,
    ) async {
      savedLibrary = call.positionalArguments[1] as String;
    });
    when(
      () => preferences.getString('library'),
    ).thenAnswer((_) async => savedLibrary);
  });

  test(
    'given nothing saved when reading the library then it is empty',
    () async {
      expect(await datasource.getGames(), isEmpty);
    },
  );

  test(
    'given saved games when reading them back then they are the same',
    () async {
      await datasource.saveGames([
        LibraryGameEntity(
          id: 'puzzle-1',
          path: '/apps/puzzle.apk',
          name: 'Puzzle',
          kind: GameFileKindEnum.android,
          addedAt: DateTime.utc(2026, 12, 18, 10),
        ),
      ]);

      final games = await datasource.getGames();

      expect(games.single.id, 'puzzle-1');
      expect(games.single.path, '/apps/puzzle.apk');
      expect(games.single.name, 'Puzzle');
      expect(games.single.kind, GameFileKindEnum.android);
      expect(games.single.addedAt, DateTime.utc(2026, 12, 18, 10));
    },
  );
}
