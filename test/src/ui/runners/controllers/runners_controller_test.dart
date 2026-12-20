import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:linux_gaming/src/domain/dto/entities/runners/found_runners_entity.dart';
import 'package:linux_gaming/src/domain/dto/entities/runners/runner_entity.dart';
import 'package:linux_gaming/src/domain/dto/entities/runners/runner_kind_enum.dart';
import 'package:linux_gaming/src/domain/dto/entities/runners/runner_location_enum.dart';
import 'package:linux_gaming/src/domain/repositories/desktop_repository.dart';
import 'package:linux_gaming/src/domain/repositories/runner_repository.dart';
import 'package:linux_gaming/src/ui/runners/controllers/runners_controller.dart';
import 'package:linux_gaming/src/ui/runners/controllers/runners_store.dart';
import 'package:mocktail/mocktail.dart';

class MockRunnerRepository extends Mock implements RunnerRepository {}

class MockDesktopRepository extends Mock implements DesktopRepository {}

void main() {
  const steamProton = RunnerEntity(
    name: 'GE-Proton11-18',
    folder: '/steam/GE-Proton11-18',
    kind: RunnerKindEnum.proton,
    location: RunnerLocationEnum.steam,
  );
  const foundRunners = FoundRunnersEntity(
    runners: [steamProton],
    umuLauncherVersion: '1.4.4',
  );

  late MockRunnerRepository repository;
  late RunnersStore store;
  late RunnersController controller;

  setUpAll(() {
    registerFallbackValue(steamProton);
  });

  setUp(() {
    repository = MockRunnerRepository();
    store = RunnersStore();
    controller = RunnersController(
      repository,
      MockDesktopRepository(),
      store: store,
    );

    when(
      () => repository.getAppRunnersFolder(),
    ).thenAnswer((_) async => const Result.success('/data/runners'));
  });

  test(
    'given nothing was ever searched when the page opens then it waits for the button without searching',
    () async {
      when(
        () => repository.getSavedRunners(),
      ).thenAnswer((_) async => const Result.success(null));

      await controller.init();

      expect(
        (store.state as RunnersStoreEmptyState).hasSearched,
        isFalse,
      );
      verifyNever(() => repository.findRunners());
    },
  );

  test(
    'given runners found before when the page opens then it shows them without searching',
    () async {
      when(
        () => repository.getSavedRunners(),
      ).thenAnswer((_) async => const Result.success(foundRunners));

      await controller.init();

      expect(
        (store.state as RunnersStoreSuccessState).foundRunners,
        same(foundRunners),
      );
      verifyNever(() => repository.findRunners());
    },
  );

  test(
    'given the button is pressed and nothing is found then it says the search found none',
    () async {
      when(() => repository.findRunners()).thenAnswer(
        (_) async => const Result.success(FoundRunnersEntity(runners: [])),
      );

      await controller.findRunners();

      expect((store.state as RunnersStoreEmptyState).hasSearched, isTrue);
    },
  );

  test(
    'given a failure when searching then it shows it and reports it',
    () async {
      final failure = UnsupportedPlatformFailure('runners', StackTrace.current);

      when(
        () => repository.findRunners(),
      ).thenAnswer((_) async => Result.failure(failure));

      await expectLater(controller.findRunners(), throwsA(same(failure)));

      expect(store.state, isA<RunnersStoreFailureState>());
    },
  );

  test(
    'given a runner being copied then it is busy until the copy ends',
    () async {
      final busyWhileCopying = <bool>[];

      when(() => repository.copyRunnerToAppFolder(any())).thenAnswer((_) async {
        busyWhileCopying.add(
          store.copyingRunnerFolders.contains(steamProton.folder),
        );

        return const Result.success(foundRunners);
      });

      await controller.copyToAppFolder(steamProton);

      expect(busyWhileCopying, [true]);
      expect(store.copyingRunnerFolders, isEmpty);
      expect(store.state, isA<RunnersStoreSuccessState>());
    },
  );
}
