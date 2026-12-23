import '../../../domain/dto/params/library/play_game_params_entity.dart';
import '../../../domain/repositories/desktop_repository.dart';
import '../../../domain/repositories/game_launch_repository.dart';
import 'setup_launch_options_controller.dart';
import 'setup_store.dart';

class SetupLaunchCommandController {
  const SetupLaunchCommandController(
    this.gameLaunchRepository,
    this.desktopRepository, {
    required this.store,
    required this.launchOptionsController,
  });

  final GameLaunchRepository gameLaunchRepository;
  final DesktopRepository desktopRepository;
  final SetupStore store;
  final SetupLaunchOptionsController launchOptionsController;

  Future<void> showLaunchCommand() async {
    final state = store.state;

    if (state is! SetupStoreSuccessState) {
      return;
    }

    final gameFile = state.gameFile;
    final describeResult = await gameLaunchRepository.describeLaunchCommand(
      PlayGameParamsEntity(
        gameId: gameFile.id,
        path: gameFile.path,
        kind: gameFile.kind,
        runnerFolder: store.selectedRunnerFolder,
        launchOptions: launchOptionsController.chosenLaunchOptions,
      ),
    );

    if (describeResult.isFailure) {
      store.launchCommandPreview.clear();
      describeResult.failure.throwError();
    }

    store.launchCommandPreview.text = describeResult.success ?? '';
  }

  Future<void> copyLaunchCommand() async {
    final copyResult = await desktopRepository.copyText(
      store.launchCommandPreview.text,
    );

    if (copyResult.isFailure) {
      copyResult.failure.throwError();
    }
  }
}
