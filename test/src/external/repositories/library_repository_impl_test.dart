import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:linux_gaming/src/domain/dto/entities/library/game_file_kind_enum.dart';
import 'package:linux_gaming/src/domain/dto/entities/library/library_game_entity.dart';
import 'package:linux_gaming/src/domain/dto/params/library/add_library_game_params_entity.dart';
import 'package:linux_gaming/src/external/datasources/app_folders_datasource.dart';
import 'package:linux_gaming/src/external/datasources/game_icon_datasource.dart';
import 'package:linux_gaming/src/external/datasources/library_datasource.dart';
import 'package:linux_gaming/src/external/repositories/library_repository_impl.dart';
import 'package:mocktail/mocktail.dart';

class MockLibraryDatasource extends Mock implements LibraryDatasource {}

class MockGameIconDatasource extends Mock implements GameIconDatasource {}

class MockAppFoldersDatasource extends Mock implements AppFoldersDatasource {}

void main() {
  final addedAt = DateTime(2026, 12, 18);
  final savedIcon = Uint8List.fromList([1, 2, 3]);
  final extractedIcon = Uint8List.fromList([4, 5, 6]);
  final savedGame = LibraryGameEntity(
    id: 'old-1',
    path: '/games/old.exe',
    name: 'Old',
    kind: GameFileKindEnum.windows,
    addedAt: DateTime(2026, 1, 1),
  );

  late MockLibraryDatasource datasource;
  late MockGameIconDatasource iconDatasource;
  late MockAppFoldersDatasource appFolders;
  late LibraryRepositoryImpl repository;
  late List<LibraryGameEntity> gamesSaved;

  setUpAll(() {
    registerFallbackValue(Uint8List(0));
    registerFallbackValue(GameFileKindEnum.windows);
  });

  setUp(() {
    datasource = MockLibraryDatasource();
    iconDatasource = MockGameIconDatasource();
    appFolders = MockAppFoldersDatasource();
    when(
      () => appFolders.prefixFolderOf(any()),
    ).thenAnswer((call) => '/prefixes/${call.positionalArguments[0]}');
    repository = LibraryRepositoryImpl(
      datasource,
      iconDatasource,
      appFolders,
      currentTime: () => addedAt,
    );
    gamesSaved = [];

    when(() => datasource.getGames()).thenAnswer((_) async => [savedGame]);
    when(() => datasource.saveGames(any())).thenAnswer((call) async {
      gamesSaved = call.positionalArguments[0] as List<LibraryGameEntity>;
    });
    when(() => iconDatasource.saveIcon(any(), any())).thenAnswer((_) async {});
    when(() => iconDatasource.deleteIcon(any())).thenAnswer((_) async {});
  });

  test(
    'given a new game when adding it then it comes first, before the saved ones',
    () async {
      final result = await repository.addGame(
        const AddLibraryGameParamsEntity(
          path: '/games/new.exe',
          name: 'New',
          kind: GameFileKindEnum.windows,
        ),
      );

      expect(result.success.addedAt, addedAt);
      expect(gamesSaved.map((game) => game.name), ['New', 'Old']);
    },
  );

  test(
    'given a game already in the library when adding it again then it is replaced and keeps when it was added',
    () async {
      await repository.addGame(
        const AddLibraryGameParamsEntity(
          path: '/games/old.exe',
          name: 'Renamed',
          kind: GameFileKindEnum.windows,
        ),
      );

      expect(gamesSaved.map((game) => game.name), ['Renamed']);
      expect(gamesSaved.single.addedAt, DateTime(2026, 1, 1));
    },
  );

  test(
    'given a game with an icon when adding it then the icon is saved under its id',
    () async {
      final result = await repository.addGame(
        AddLibraryGameParamsEntity(
          path: '/games/new.exe',
          name: 'New',
          kind: GameFileKindEnum.windows,
          icon: savedIcon,
        ),
      );

      verify(() => iconDatasource.saveIcon(result.success.id, savedIcon));
    },
  );

  test(
    'given a saved icon when reading the library then the game has it',
    () async {
      when(() => iconDatasource.readIcon('old-1')).thenAnswer(
        (_) async => savedIcon,
      );
      when(() => datasource.gameFileExists(any())).thenReturn(true);

      final result = await repository.getGames();

      expect(result.success.single.icon, savedIcon);
      expect(result.success.single.prefixFolder, '/prefixes/old-1');
      verifyNever(() => iconDatasource.extractIcon(any(), any()));
    },
  );

  test(
    'given no saved icon when reading the library then it is extracted and saved',
    () async {
      when(
        () => iconDatasource.readIcon('old-1'),
      ).thenAnswer((_) async => null);
      when(() => datasource.gameFileExists('/games/old.exe')).thenReturn(true);
      when(
        () => iconDatasource.extractIcon(
          '/games/old.exe',
          GameFileKindEnum.windows,
        ),
      ).thenAnswer((_) async => extractedIcon);

      final result = await repository.getGames();

      expect(result.success.single.icon, extractedIcon);
      verify(() => iconDatasource.saveIcon('old-1', extractedIcon));
    },
  );

  test(
    'given a game removed then its entry and icon are gone',
    () async {
      await repository.removeGame('old-1');

      expect(gamesSaved, isEmpty);
      verify(() => iconDatasource.deleteIcon('old-1'));
    },
  );
}
