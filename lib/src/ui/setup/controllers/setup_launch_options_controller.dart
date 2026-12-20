import '../../../domain/dto/entities/library/game_launch_options_entity.dart';
import '../../../domain/dto/entities/library/window_mode_enum.dart';
import 'setup_store.dart';

class SetupLaunchOptionsController {
  const SetupLaunchOptionsController({required this.store});

  final SetupStore store;

  GameLaunchOptionsEntity get chosenLaunchOptions {
    const defaults = GameLaunchOptionsEntity();
    final typedWidth = int.tryParse(store.windowWidth.text.trim());
    final typedHeight = int.tryParse(store.windowHeight.text.trim());

    return GameLaunchOptionsEntity(
      windowMode: store.windowMode,
      windowWidth: typedWidth ?? defaults.windowWidth,
      windowHeight: typedHeight ?? defaults.windowHeight,
      usesMangoHud: store.usesMangoHud,
      usesGameMode: store.usesGameMode,
      launchArguments: store.launchArguments.text.trim(),
      environmentVariableLines: store.environmentVariableLines.text.trim(),
    );
  }

  void showSavedOptions(GameLaunchOptionsEntity launchOptions) {
    store.windowMode = launchOptions.windowMode;
    store.windowWidth.text = '${launchOptions.windowWidth}';
    store.windowHeight.text = '${launchOptions.windowHeight}';
    store.usesMangoHud = launchOptions.usesMangoHud;
    store.usesGameMode = launchOptions.usesGameMode;
    store.launchArguments.text = launchOptions.launchArguments;
    store.environmentVariableLines.text =
        launchOptions.environmentVariableLines;
  }

  void chooseWindowMode(WindowModeEnum windowMode) {
    store.windowMode = windowMode;
  }

  void chooseWindowSize({required int width, required int height}) {
    store.windowWidth.text = '$width';
    store.windowHeight.text = '$height';
  }

  void chooseToUseMangoHud(bool shouldUseMangoHud) {
    store.usesMangoHud = shouldUseMangoHud;
  }

  void chooseToUseGameMode(bool shouldUseGameMode) {
    store.usesGameMode = shouldUseGameMode;
  }
}
