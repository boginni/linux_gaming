import 'window_mode_enum.dart';

class GameLaunchOptionsEntity {
  const GameLaunchOptionsEntity({
    this.windowMode = WindowModeEnum.likeTheGameWants,
    this.windowWidth = 1920,
    this.windowHeight = 1080,
    this.usesMangoHud = false,
    this.usesGameMode = false,
    this.launchArguments = '',
    this.environmentVariableLines = '',
  });

  final WindowModeEnum windowMode;
  final int windowWidth;
  final int windowHeight;
  final bool usesMangoHud;
  final bool usesGameMode;
  final String launchArguments;
  final String environmentVariableLines;
}
