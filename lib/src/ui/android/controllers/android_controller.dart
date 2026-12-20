import '../../../domain/dto/entities/android/android_environment_entity.dart';
import '../../../domain/repositories/android_environment_repository.dart';
import '../../../domain/repositories/desktop_repository.dart';
import 'android_store.dart';
import 'emulator_launch_options_controller.dart';

class AndroidController {
  const AndroidController(
    this.repository,
    this.desktopRepository, {
    required this.store,
    required this.emulatorLaunchOptionsController,
    this.countdownSeconds = 3,
    this.countdownStep = const Duration(seconds: 1),
  });

  final AndroidEnvironmentRepository repository;
  final DesktopRepository desktopRepository;
  final AndroidStore store;
  final EmulatorLaunchOptionsController emulatorLaunchOptionsController;
  final int countdownSeconds;
  final Duration countdownStep;

  Future<void> init() async {
    final hasNotLoadedYet = store.state is AndroidStoreInitialState;

    if (hasNotLoadedYet) {
      await loadSavedEnvironments();
      await findRunningEnvironments();
    }
  }

  Future<void> loadSavedEnvironments() async {
    store.state = AndroidStoreState.loading();

    final result = await repository.getSavedEnvironments();

    if (result.isFailure) {
      store.state = AndroidStoreState.failure(result.failure);
      result.failure.throwError();
    }

    final savedEnvironments = result.success;

    if (savedEnvironments == null) {
      store.state = AndroidStoreState.empty();

      return;
    }

    store.state = AndroidStoreState.success(savedEnvironments);
  }

  Future<void> copyCommand(String command) async {
    final copyResult = await desktopRepository.copyText(command);

    if (copyResult.isFailure) {
      copyResult.failure.throwError();
    }
  }

  Future<void> openLink(String url) async {
    final openResult = await desktopRepository.openLink(url);

    if (openResult.isFailure) {
      openResult.failure.throwError();
    }
  }

  Future<void> findEnvironments() async {
    store.state = AndroidStoreState.loading();

    final result = await repository.findEnvironments();

    if (result.isFailure) {
      store.state = AndroidStoreState.failure(result.failure);
      result.failure.throwError();
    }

    store.state = AndroidStoreState.success(result.success);
    await findRunningEnvironments();
  }

  Future<void> findRunningEnvironments() async {
    final runningResult = await repository.findRunningEnvironmentIds();

    if (runningResult.isFailure) {
      runningResult.failure.throwError();
    }

    store.runningEnvironmentIds = runningResult.success;
  }

  Future<void> startEnvironment(AndroidEnvironmentEntity environment) async {
    store.startingEnvironmentIds = {
      ...store.startingEnvironmentIds,
      environment.id,
    };

    final startResult = await repository.startEnvironment(environment);

    store.startingEnvironmentIds = store.startingEnvironmentIds.difference({
      environment.id,
    });

    if (startResult.isFailure) {
      startResult.failure.throwError();
    }

    await findRunningEnvironments();
  }

  Future<void> startEnvironmentAfterCountdown(
    AndroidEnvironmentEntity environment,
  ) async {
    for (
      var secondsLeft = countdownSeconds;
      secondsLeft > 0;
      secondsLeft = secondsLeft - 1
    ) {
      store.countdownSecondsByEnvironmentId = {
        ...store.countdownSecondsByEnvironmentId,
        environment.id: secondsLeft,
      };

      await Future<void>.delayed(countdownStep);

      final countdownShown =
          store.countdownSecondsByEnvironmentId[environment.id];
      final wasCancelled = countdownShown != secondsLeft;

      if (wasCancelled) {
        return;
      }
    }

    cancelStart(environment.id);
    await startEnvironment(environment);
  }

  void cancelStart(String environmentId) {
    store.countdownSecondsByEnvironmentId = Map.of(
      store.countdownSecondsByEnvironmentId,
    )..remove(environmentId);
  }

  Future<void> stopEnvironment(AndroidEnvironmentEntity environment) async {
    store.stoppingEnvironmentIds = {
      ...store.stoppingEnvironmentIds,
      environment.id,
    };

    final stopResult = await repository.stopEnvironment(environment);

    store.stoppingEnvironmentIds = store.stoppingEnvironmentIds.difference({
      environment.id,
    });

    if (stopResult.isFailure) {
      stopResult.failure.throwError();
    }

    await findRunningEnvironments();
  }

  Future<void> forceStopEnvironment(
    AndroidEnvironmentEntity environment,
  ) async {
    final forceStopResult = await repository.forceStopEnvironment(environment);

    if (forceStopResult.isFailure) {
      forceStopResult.failure.throwError();
    }

    await findRunningEnvironments();
  }
}
