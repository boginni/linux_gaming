import '../../../domain/dto/entities/library/game_launch_options_entity.dart';
import '../../../domain/dto/entities/library/window_mode_enum.dart';
import 'launch_arguments_model.dart';

class LaunchCommandModel {
  const LaunchCommandModel({
    required this.program,
    required this.arguments,
    required this.environment,
    required this.toolsThatMustBeInstalled,
  });

  final String program;
  final List<String> arguments;
  final Map<String, String> environment;
  final List<String> toolsThatMustBeInstalled;

  /// Builds the command that starts [gamePath] with [launchOptions].
  ///
  /// QUIRK: `platform_io` can't set a process's working folder yet, and many
  /// games only find their files from their own folder, so `env -C` sets it.
  factory LaunchCommandModel.forGame({
    required String gamePath,
    required String gameFolder,
    required List<String> runnerCommand,
    required Map<String, String> runnerEnvironment,
    required GameLaunchOptionsEntity launchOptions,
    String virtualDesktopName = 'linux_gaming',
  }) {
    final windowSize =
        '${launchOptions.windowWidth}x${launchOptions.windowHeight}';
    final width = '${launchOptions.windowWidth}';
    final height = '${launchOptions.windowHeight}';
    final windowMode = launchOptions.windowMode;
    final isInVirtualDesktop = windowMode == WindowModeEnum.wineVirtualDesktop;
    final isInGamescope = windowMode == WindowModeEnum.gamescope;
    final launchArguments = LaunchArgumentsModel.parse(
      launchOptions.launchArguments,
    );
    final wrapperCommand = launchArguments.wrapperCommand;

    return LaunchCommandModel(
      program: 'env',
      arguments: [
        '-C',
        gameFolder,
        ...wrapperCommand,
        if (launchOptions.usesGameMode) 'gamemoderun',
        if (isInGamescope) ...[
          'gamescope',
          '-W',
          width,
          '-H',
          height,
          '-w',
          width,
          '-h',
          height,
          '--',
        ],
        ...runnerCommand,
        if (isInVirtualDesktop) ...[
          'explorer',
          '/desktop=$virtualDesktopName,$windowSize',
        ],
        gamePath,
        ...launchArguments.gameArguments,
      ],
      environment: {
        ...runnerEnvironment,
        if (launchOptions.usesMangoHud) 'MANGOHUD': '1',
        ...launchArguments.environment,
        ...readEnvironmentVariables(launchOptions.environmentVariableLines),
      },
      toolsThatMustBeInstalled: [
        if (wrapperCommand.isNotEmpty) wrapperCommand.first,
        if (launchOptions.usesGameMode) 'gamemoderun',
        if (isInGamescope) 'gamescope',
        if (launchOptions.usesMangoHud) 'mangohud',
      ],
    );
  }

  static Map<String, String> readEnvironmentVariables(String variablesText) {
    final variables = <String, String>{};

    for (final line in variablesText.split('\n')) {
      final equalsIndex = line.indexOf('=');
      final name = equalsIndex > 0 ? line.substring(0, equalsIndex).trim() : '';

      if (name.isNotEmpty) {
        final typedVariableValue = line.substring(equalsIndex + 1).trim();

        variables[name] = withoutSurroundingQuotes(typedVariableValue);
      }
    }

    return variables;
  }

  static String withoutSurroundingQuotes(String typedText) {
    final isLongEnoughToBeQuoted = typedText.length >= 2;
    final isDoubleQuoted = typedText.startsWith('"') && typedText.endsWith('"');
    final isSingleQuoted = typedText.startsWith("'") && typedText.endsWith("'");
    final isQuoted =
        isLongEnoughToBeQuoted && (isDoubleQuoted || isSingleQuoted);

    return isQuoted ? typedText.substring(1, typedText.length - 1) : typedText;
  }
}
