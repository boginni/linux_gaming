import '../../../domain/dto/entities/runners/found_runners_entity.dart';
import '../../../domain/dto/entities/runners/runner_entity.dart';
import '../../../domain/repositories/desktop_repository.dart';
import '../../../domain/repositories/runner_repository.dart';
import 'runners_store.dart';

class RunnersController {
  const RunnersController(
    this.repository,
    this.desktopRepository, {
    required this.store,
  });

  final RunnerRepository repository;
  final DesktopRepository desktopRepository;
  final RunnersStore store;

  Future<void> init() async {
    final hasNotLoadedYet = store.state is RunnersStoreInitialState;

    if (hasNotLoadedYet) {
      await loadAppRunnersFolder();
      await loadSavedRunners();
    }
  }

  Future<void> loadAppRunnersFolder() async {
    final folderResult = await repository.getAppRunnersFolder();

    if (folderResult.isFailure) {
      folderResult.failure.throwError();
    }

    store.appRunnersFolder = folderResult.success;
  }

  Future<void> showInFiles(String path) async {
    final showResult = await desktopRepository.showInFiles(path);

    if (showResult.isFailure) {
      showResult.failure.throwError();
    }
  }

  Future<void> loadSavedRunners() async {
    store.state = RunnersStoreState.loading();

    final result = await repository.getSavedRunners();

    if (result.isFailure) {
      store.state = RunnersStoreState.failure(result.failure);
      result.failure.throwError();
    }

    final savedRunners = result.success;

    if (savedRunners == null) {
      store.state = RunnersStoreState.empty(hasSearched: false);

      return;
    }

    _showRunners(savedRunners);
  }

  Future<void> findRunners() async {
    store.state = RunnersStoreState.loading();

    final result = await repository.findRunners();

    if (result.isFailure) {
      store.state = RunnersStoreState.failure(result.failure);
      result.failure.throwError();
    }

    _showRunners(result.success);
  }

  Future<void> copyToAppFolder(RunnerEntity runner) async {
    store.copyingRunnerFolders = {...store.copyingRunnerFolders, runner.folder};

    final result = await repository.copyRunnerToAppFolder(runner);

    store.copyingRunnerFolders = {...store.copyingRunnerFolders}
      ..remove(runner.folder);

    if (result.isFailure) {
      result.failure.throwError();
    }

    _showRunners(result.success);
  }

  Future<void> removeCopy(RunnerEntity runner) async {
    store.copyingRunnerFolders = {...store.copyingRunnerFolders, runner.folder};

    final result = await repository.removeRunnerCopy(runner);

    store.copyingRunnerFolders = {...store.copyingRunnerFolders}
      ..remove(runner.folder);

    if (result.isFailure) {
      result.failure.throwError();
    }

    _showRunners(result.success);
  }

  void _showRunners(FoundRunnersEntity foundRunners) {
    if (foundRunners.runners.isEmpty) {
      store.state = RunnersStoreState.empty(hasSearched: true);

      return;
    }

    store.state = RunnersStoreState.success(foundRunners);
  }
}
