import '../../../domain/dto/entities/library/game_launch_options_entity.dart';
import '../../../domain/dto/entities/library/window_mode_enum.dart';

class GameLaunchOptionsModel {
  const GameLaunchOptionsModel(this.launchOptions);

  final GameLaunchOptionsEntity launchOptions;

  factory GameLaunchOptionsModel.fromJson(Map<String, dynamic> optionsJson) {
    const defaults = GameLaunchOptionsEntity();
    final windowModeName = optionsJson['windowMode'] as String?;
    final windowMode = WindowModeEnum.values
        .where((windowMode) => windowMode.name == windowModeName)
        .firstOrNull;

    return GameLaunchOptionsModel(
      GameLaunchOptionsEntity(
        windowMode: windowMode ?? defaults.windowMode,
        windowWidth: optionsJson['windowWidth'] as int? ?? defaults.windowWidth,
        windowHeight:
            optionsJson['windowHeight'] as int? ?? defaults.windowHeight,
        usesMangoHud:
            optionsJson['usesMangoHud'] as bool? ?? defaults.usesMangoHud,
        usesGameMode:
            optionsJson['usesGameMode'] as bool? ?? defaults.usesGameMode,
        launchArguments:
            optionsJson['launchArguments'] as String? ??
            defaults.launchArguments,
        environmentVariableLines:
            optionsJson['environmentVariables'] as String? ??
            defaults.environmentVariableLines,
      ),
    );
  }

  Map<String, dynamic> toJson() => {
    'windowMode': launchOptions.windowMode.name,
    'windowWidth': launchOptions.windowWidth,
    'windowHeight': launchOptions.windowHeight,
    'usesMangoHud': launchOptions.usesMangoHud,
    'usesGameMode': launchOptions.usesGameMode,
    'launchArguments': launchOptions.launchArguments,
    'environmentVariables': launchOptions.environmentVariableLines,
  };
}
