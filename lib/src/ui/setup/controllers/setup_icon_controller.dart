import '../../../domain/dto/entities/library/game_file_entity.dart';
import '../../../domain/repositories/game_file_repository.dart';
import 'setup_store.dart';

class SetupIconController {
  const SetupIconController(
    this.gameFileRepository, {
    required this.store,
    this.largestFileSearchedOnOpen = 256 * 1024 * 1024,
  });

  final GameFileRepository gameFileRepository;
  final SetupStore store;

  /// MEASURED: the whole file is read, so bigger files wait for [lookForIcon].
  final int largestFileSearchedOnOpen;

  Future<void> lookForIconIfSmall(GameFileEntity gameFile) async {
    final isSmallEnoughToSearchNow =
        gameFile.byteCount <= largestFileSearchedOnOpen;

    if (store.icon == null && isSmallEnoughToSearchNow) {
      await lookForIcon();
    }
  }

  Future<void> lookForIcon() async {
    final state = store.state;

    if (state is! SetupStoreSuccessState) {
      return;
    }

    store.isLookingForIcon = true;

    final iconResult = await gameFileRepository.extractIcon(state.gameFile);

    store.isLookingForIcon = false;

    if (iconResult.isFailure) {
      iconResult.failure.throwError();
    }

    store.icon = iconResult.success ?? store.icon;
  }

  Future<void> chooseIcon({required String typeLabel}) async {
    final iconResult = await gameFileRepository.pickIconImage(
      typeLabel: typeLabel,
    );

    if (iconResult.isFailure) {
      iconResult.failure.throwError();
    }

    final chosenIcon = iconResult.success;

    if (chosenIcon != null) {
      store.icon = chosenIcon;
    }
  }
}
