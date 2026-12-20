import '../../../domain/dto/entities/library/game_launch_options_entity.dart';
import '../../../domain/dto/entities/library/window_mode_enum.dart';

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
    final usesVirtualDesktop = windowMode == WindowModeEnum.wineVirtualDesktop;
    final usesGamescope = windowMode == WindowModeEnum.gamescope;
    final gameArguments = splitLaunchArguments(launchOptions.launchArguments);

    return LaunchCommandModel(
      program: 'env',
      arguments: [
        '-C',
        gameFolder,
        if (launchOptions.usesGameMode) 'gamemoderun',
        if (usesGamescope) ...[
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
        if (usesVirtualDesktop) ...[
          'explorer',
          '/desktop=$virtualDesktopName,$windowSize',
        ],
        gamePath,
        ...gameArguments,
      ],
      environment: {
        ...runnerEnvironment,
        if (launchOptions.usesMangoHud) 'MANGOHUD': '1',
        ...readEnvironmentVariables(launchOptions.environmentVariableLines),
      },
      toolsThatMustBeInstalled: [
        if (launchOptions.usesGameMode) 'gamemoderun',
        if (usesGamescope) 'gamescope',
        if (launchOptions.usesMangoHud) 'mangohud',
      ],
    );
  }

  static List<String> splitLaunchArguments(String launchArguments) {
    final argumentPattern = RegExp(r'''"([^"]*)"|'([^']*)'|(\S+)''');

    return [
      for (final match in argumentPattern.allMatches(launchArguments))
        match.group(1) ?? match.group(2) ?? match.group(3) ?? '',
    ];
  }

  static Map<String, String> readEnvironmentVariables(String variablesText) {
    final variables = <String, String>{};

    for (final line in variablesText.split('\n')) {
      final equalsIndex = line.indexOf('=');
      final name = equalsIndex > 0 ? line.substring(0, equalsIndex).trim() : '';

      if (name.isNotEmpty) {
        variables[name] = line.substring(equalsIndex + 1).trim();
      }
    }

    return variables;
  }
}
