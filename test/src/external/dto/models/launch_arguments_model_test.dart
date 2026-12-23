import 'package:flutter_test/flutter_test.dart';
import 'package:linux_gaming/src/external/dto/models/launch_arguments_model.dart';

void main() {
  test(
    'given quoted launch arguments when split then quoted parts stay whole and join the text next to them',
    () {
      expect(
        LaunchArgumentsModel.splitWords(
          '-windowed  -config "My Config.ini" \'-a b\' A="b c" C:\\Games',
        ),
        ['-windowed', '-config', 'My Config.ini', '-a b', 'A=b c', r'C:\Games'],
      );
    },
  );

  test(
    'given variables before the arguments and no %command% when parsed then the leading variables go to the environment',
    () {
      final launchArguments = LaunchArgumentsModel.parse(
        'WINEDLLOVERRIDES="version=n,b" DXVK_HUD=fps -windowed -mode=fast',
      );

      expect(launchArguments.environment, {
        'WINEDLLOVERRIDES': 'version=n,b',
        'DXVK_HUD': 'fps',
      });
      expect(launchArguments.wrapperCommand, isEmpty);
      expect(launchArguments.gameArguments, ['-windowed', '-mode=fast']);
    },
  );

  test(
    'given only a variable and %command% when parsed then nothing goes to the game',
    () {
      final launchArguments = LaunchArgumentsModel.parse(
        'WINEDLLOVERRIDES="version=n,b" %command%',
      );

      expect(launchArguments.environment, {'WINEDLLOVERRIDES': 'version=n,b'});
      expect(launchArguments.wrapperCommand, isEmpty);
      expect(launchArguments.gameArguments, isEmpty);
    },
  );
}
