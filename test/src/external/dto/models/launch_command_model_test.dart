import 'package:flutter_test/flutter_test.dart';
import 'package:linux_gaming/src/domain/dto/entities/library/game_launch_options_entity.dart';
import 'package:linux_gaming/src/domain/dto/entities/library/window_mode_enum.dart';
import 'package:linux_gaming/src/external/dto/models/game_launch_options_model.dart';
import 'package:linux_gaming/src/external/dto/models/launch_command_model.dart';

void main() {
  test(
    'given quoted launch arguments when split then quoted parts stay whole',
    () {
      expect(
        LaunchCommandModel.splitLaunchArguments(
          '-windowed  -config "My Config.ini" \'-a b\'',
        ),
        ['-windowed', '-config', 'My Config.ini', '-a b'],
      );
    },
  );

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
