import 'dart:async';

import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:linux_gaming/src/domain/dto/entities/android/android_environment_entity.dart';
import 'package:linux_gaming/src/domain/dto/entities/android/android_environment_kind_enum.dart';
import 'package:linux_gaming/src/domain/repositories/android_environment_repository.dart';
import 'package:linux_gaming/src/domain/repositories/desktop_repository.dart';
import 'package:linux_gaming/src/ui/android/controllers/android_controller.dart';
import 'package:linux_gaming/src/ui/android/controllers/android_store.dart';
import 'package:linux_gaming/src/ui/android/controllers/emulator_launch_options_controller.dart';
import 'package:mocktail/mocktail.dart';

class MockAndroidEnvironmentRepository extends Mock
    implements AndroidEnvironmentRepository {}

class MockDesktopRepository extends Mock implements DesktopRepository {}

void main() {
  setUpAll(() {
    registerFallbackValue(
      const AndroidEnvironmentEntity(
        id: '',
        name: '',
        kind: AndroidEnvironmentKindEnum.emulator,
        abis: [],
        hasPlayStore: false,
      ),
    );
  });

  const mediumPhone = AndroidEnvironmentEntity(
    id: 'emulator:Medium_Phone',
    name: 'Medium Phone',
    kind: AndroidEnvironmentKindEnum.emulator,
    abis: ['x86_64'],
    hasPlayStore: true,
    apiLevel: 37,
  );

  test(
    'given an emulator when starting it then it shows as starting until Android has booted',
    () async {
      final repository = MockAndroidEnvironmentRepository();
      final store = AndroidStore();
      final controller = AndroidController(
        repository,
        MockDesktopRepository(),
        store: store,
        emulatorLaunchOptionsController: EmulatorLaunchOptionsController(
          repository,
          store: store.emulatorLaunchOptions,
        ),
      );
      final bootFinished = Completer<Result<void>>();

      when(
        () => repository.startEnvironment(mediumPhone),
      ).thenAnswer((_) => bootFinished.future);
      when(repository.findRunningEnvironmentIds).thenAnswer(
        (_) async => const Result.success({'emulator:Medium_Phone'}),
      );

      final starting = controller.startEnvironment(mediumPhone);

      expect(store.startingEnvironmentIds, {'emulator:Medium_Phone'});

      bootFinished.complete(const Result.success());
      await starting;

      expect(store.startingEnvironmentIds, isEmpty);
      expect(store.runningEnvironmentIds, {'emulator:Medium_Phone'});
    },
  );

  group('given the countdown before starting', () {
    late MockAndroidEnvironmentRepository repository;
    late AndroidStore store;
    late AndroidController controller;

    setUp(() {
      repository = MockAndroidEnvironmentRepository();
      store = AndroidStore();
      controller = AndroidController(
        repository,
        MockDesktopRepository(),
        store: store,
        emulatorLaunchOptionsController: EmulatorLaunchOptionsController(
          repository,
          store: store.emulatorLaunchOptions,
        ),
        countdownStep: const Duration(milliseconds: 10),
      );

      when(
        () => repository.startEnvironment(mediumPhone),
      ).thenAnswer((_) async => const Result.success());
      when(
        () => repository.stopEnvironment(mediumPhone),
      ).thenAnswer((_) async => const Result.success());
      when(
        () => repository.findRunningEnvironmentIds(),
      ).thenAnswer((_) async => const Result.success({}));
    });

    test(
      'when it reaches zero then the device starts and the countdown is gone',
      () async {
        final starting = controller.startEnvironmentAfterCountdown(mediumPhone);

        expect(store.countdownSecondsByEnvironmentId, {
          'emulator:Medium_Phone': 3,
        });

        await starting;

        verify(() => repository.startEnvironment(mediumPhone)).called(1);
        expect(store.countdownSecondsByEnvironmentId, isEmpty);
      },
    );

    test('when cancelled then the device never starts', () async {
      final starting = controller.startEnvironmentAfterCountdown(mediumPhone);

      controller.cancelStart(mediumPhone.id);
      await starting;

      verifyNever(() => repository.startEnvironment(any()));
      expect(store.countdownSecondsByEnvironmentId, isEmpty);
    });

    test(
      'when a running device is stopped then it shows as stopping until it closes',
      () async {
        final stopFinished = Completer<Result<void>>();

        when(
          () => repository.stopEnvironment(mediumPhone),
        ).thenAnswer((_) => stopFinished.future);

        final stopping = controller.stopEnvironment(mediumPhone);

        expect(store.stoppingEnvironmentIds, {'emulator:Medium_Phone'});

        stopFinished.complete(const Result.success());
        await stopping;

        expect(store.stoppingEnvironmentIds, isEmpty);
      },
    );
  });
}
