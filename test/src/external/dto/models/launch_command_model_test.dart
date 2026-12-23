import 'package:flutter_test/flutter_test.dart';
import 'package:linux_gaming/src/domain/dto/entities/library/game_launch_options_entity.dart';
import 'package:linux_gaming/src/domain/dto/entities/library/window_mode_enum.dart';
import 'package:linux_gaming/src/external/dto/models/game_launch_options_model.dart';
import 'package:linux_gaming/src/external/dto/models/launch_command_model.dart';

void main() {
  test(
    'given environment lines when read then names without a value are kept and blank lines skipped',
    () {
      expect(
        LaunchCommandModel.readEnvironmentVariables(
          'DXVK_HUD=fps\n\n=nothing\n PROTON_LOG = 1 \nEMPTY=',
        ),
        {'DXVK_HUD': 'fps', 'PROTON_LOG': '1', 'EMPTY': ''},
      );
    },
  );

  test(
    'given a quoted value in the environment lines when read then the quotes are removed',
    () {
      expect(
        LaunchCommandModel.readEnvironmentVariables(
          'WINEDLLOVERRIDES="version=n,b"\nDXVK_HUD=\'fps\'',
        ),
        {'WINEDLLOVERRIDES': 'version=n,b', 'DXVK_HUD': 'fps'},
      );
    },
  );

  test(
    'given Steam-style launch arguments when building the command then variables go to the environment, the wrapper before the runner and the rest to the game',
    () {
      final launchCommand = LaunchCommandModel.forGame(
        gamePath: '/games/Hollow/Game.exe',
        gameFolder: '/games/Hollow',
        runnerCommand: ['umu-run'],
        runnerEnvironment: {'WINEPREFIX': '/prefix'},
        launchOptions: const GameLaunchOptionsEntity(
          launchArguments:
              'WINEDLLOVERRIDES="version=n,b" strace -f %command% -windowed',
        ),
      );

      expect(launchCommand.arguments, [
        '-C',
        '/games/Hollow',
        'strace',
        '-f',
        'umu-run',
        '/games/Hollow/Game.exe',
        '-windowed',
      ]);
      expect(launchCommand.environment['WINEDLLOVERRIDES'], 'version=n,b');
      expect(launchCommand.toolsThatMustBeInstalled, ['strace']);
    },
  );

  test(
    'given a fixed-size window and MangoHud when building the command then explorer opens a virtual desktop',
    () {
      final launchCommand = LaunchCommandModel.forGame(
        gamePath: '/games/Hollow/Game.exe',
        gameFolder: '/games/Hollow',
        runnerCommand: ['umu-run'],
        runnerEnvironment: {'WINEPREFIX': '/prefix'},
        launchOptions: const GameLaunchOptionsEntity(
          windowMode: WindowModeEnum.wineVirtualDesktop,
          windowWidth: 1600,
          windowHeight: 900,
          usesMangoHud: true,
          environmentVariableLines: 'WINEPREFIX=/ignored-not\nDXVK_HUD=1',
        ),
      );

      expect(launchCommand.arguments, [
        '-C',
        '/games/Hollow',
        'umu-run',
        'explorer',
        '/desktop=linux_gaming,1600x900',
        '/games/Hollow/Game.exe',
      ]);
      expect(launchCommand.environment['MANGOHUD'], '1');
      expect(launchCommand.environment['DXVK_HUD'], '1');
      expect(launchCommand.toolsThatMustBeInstalled, ['mangohud']);
    },
  );

  test(
    'given a game with spaces in its path when shown as shell text then it can be pasted in a terminal',
    () {
      final launchCommand = LaunchCommandModel.forGame(
        gamePath: '/games/Venus/Course to Venus!.exe',
        gameFolder: '/games/Venus',
        runnerCommand: ['umu-run'],
        runnerEnvironment: {'WINEPREFIX': '/prefix', 'GAMEID': 'umu-default'},
        launchOptions: const GameLaunchOptionsEntity(
          environmentVariableLines: 'WINEDLLOVERRIDES="winhttp=n,b"',
        ),
      );

      expect(
        launchCommand.toShellText(),
        'cd /games/Venus\n'
        'WINEPREFIX=/prefix \\\n'
        'GAMEID=umu-default \\\n'
        'WINEDLLOVERRIDES=winhttp=n,b \\\n'
        "umu-run '/games/Venus/Course to Venus!.exe'",
      );
    },
  );

  test(
    'given words with and without special characters when quoted for a shell then only the special ones get quotes',
    () {
      expect(LaunchCommandModel.quoteForShell('/games/a.exe'), '/games/a.exe');
      expect(LaunchCommandModel.quoteForShell('My Game'), "'My Game'");
      expect(LaunchCommandModel.quoteForShell("it's"), r"'it'\''s'");
      expect(LaunchCommandModel.quoteForShell(''), "''");
    },
  );

  test(
    'given saved launch options when read back from JSON then nothing changes',
    () {
      const launchOptions = GameLaunchOptionsEntity(
        windowMode: WindowModeEnum.gamescope,
        windowWidth: 2560,
        windowHeight: 1440,
        usesGameMode: true,
        launchArguments: '-nointro',
        environmentVariableLines: 'A=1',
      );
      final readBack = GameLaunchOptionsModel.fromJson(
        const GameLaunchOptionsModel(launchOptions).toJson(),
      ).launchOptions;

      expect(readBack.windowMode, launchOptions.windowMode);
      expect(readBack.windowWidth, 2560);
      expect(readBack.windowHeight, 1440);
      expect(readBack.usesGameMode, isTrue);
      expect(readBack.launchArguments, '-nointro');
      expect(readBack.environmentVariableLines, 'A=1');
    },
  );

  test(
    'given a game saved before launch options when read then defaults are used',
    () {
      final readBack = GameLaunchOptionsModel.fromJson(const {}).launchOptions;

      expect(readBack.windowMode, WindowModeEnum.likeTheGameWants);
      expect(readBack.windowWidth, 1920);
    },
  );
}
