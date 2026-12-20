import 'dart:async';

import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:linux_gaming/src/domain/dto/entities/library/game_file_kind_enum.dart';
import 'package:linux_gaming/src/domain/dto/entities/library/library_game_entity.dart';
import 'package:linux_gaming/src/domain/dto/params/library/play_game_params_entity.dart';
import 'package:linux_gaming/src/domain/repositories/desktop_repository.dart';
import 'package:linux_gaming/src/domain/repositories/game_file_repository.dart';
import 'package:linux_gaming/src/domain/repositories/game_launch_repository.dart';
import 'package:linux_gaming/src/domain/repositories/library_repository.dart';
import 'package:linux_gaming/src/ui/library/controllers/library_controller.dart';
import 'package:linux_gaming/src/ui/library/controllers/library_store.dart';
import 'package:mocktail/mocktail.dart';

class MockLibraryRepository extends Mock implements LibraryRepository {}

class MockGameFileRepository extends Mock implements GameFileRepository {}

class MockGameLaunchRepository extends Mock implements GameLaunchRepository {}

class MockDesktopRepository extends Mock implements DesktopRepository {}

void main() {
  final game = LibraryGameEntity(
    id: 'game-1',
    path: '/games/game.exe',
    name: 'Game',
    kind: GameFileKindEnum.windows,
    addedAt: DateTime(2026),
    runnerFolder: '/runners/GE-Proton',
  );

  late MockLibraryRepository libraryRepository;
  late MockGameLaunchRepository gameLaunchRepository;
  late LibraryStore store;
  late LibraryController controller;

  setUpAll(() {
    registerFallbackValue(game.playParams);
  });

  setUp(() {
    libraryRepository = MockLibraryRepository();
    gameLaunchRepository = MockGameLaunchRepository();
    store = LibraryStore();
    when(() => gameLaunchRepository.runningGameIds).thenReturn(const {});
    when(
      () => gameLaunchRepository.watchRunningGameIds(),
    ).thenAnswer((_) => const Stream.empty());
    controller = LibraryController(
      libraryRepository,
      MockGameFileRepository(),
      gameLaunchRepository,
      MockDesktopRepository(),
      store: store,
    );
  });

  test('given no games when the library opens then it is empty', () async {
    when(
      () => libraryRepository.getGames(),
    ).thenAnswer((_) async => const Result.success([]));

    await controller.init();

    expect(store.state, isA<LibraryStoreEmptyState>());
  });

  test('given games when the library opens then it shows them', () async {
    when(() => libraryRepository.getGames()).thenAnswer(
      (_) async => Result.success([
        LibraryGameEntity(
          id: 'game-1',
          path: '/games/game.exe',
          name: 'Game',
          kind: GameFileKindEnum.windows,
          addedAt: DateTime(2026),
        ),
      ]),
    );

    await controller.init();

    expect((store.state as LibraryStoreSuccessState).games, hasLength(1));
  });

  test(
    'given a game started anywhere when the library is open then its card follows the running games',
    () async {
      final runningGameIdsChanges = StreamController<Set<String>>();

      when(() => gameLaunchRepository.runningGameIds).thenReturn(const {});
      when(
        () => gameLaunchRepository.watchRunningGameIds(),
      ).thenAnswer((_) => runningGameIdsChanges.stream);
      when(
        () => libraryRepository.getGames(),
      ).thenAnswer((_) async => Result.success([game]));

      await controller.init();
      runningGameIdsChanges.add({'game-1'});
      await pumpEventQueue();

      expect(store.runningGameIds, {'game-1'});

      runningGameIdsChanges.add({});
      await pumpEventQueue();

      expect(store.runningGameIds, isEmpty);
      store.dispose();
      await runningGameIdsChanges.close();
    },
  );

  test('given a game set up when playing it then it starts it', () async {
    when(
      () => gameLaunchRepository.play(any()),
    ).thenAnswer((_) async => const Result.success());

    await controller.play(game);

    final playParams =
        verify(() => gameLaunchRepository.play(captureAny())).captured.single
            as PlayGameParamsEntity;

    expect(playParams.gameId, 'game-1');
    expect(playParams.runnerFolder, '/runners/GE-Proton');
  });

  test(
    'given a game removed from the library then the list is loaded again',
    () async {
      when(
        () => libraryRepository.removeGame('game-1'),
      ).thenAnswer((_) async => const Result.success());
      when(
        () => libraryRepository.getGames(),
      ).thenAnswer((_) async => const Result.success([]));

      await controller.removeGame(game);

      expect(store.state, isA<LibraryStoreEmptyState>());
    },
  );
}
