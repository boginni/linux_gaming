import 'package:flutter_test/flutter_test.dart';
import 'package:linux_gaming/src/external/dto/models/avd_config_model.dart';

void main() {
  test(
    'given an emulator config when reading it then its values and API level come back',
    () {
      final config = AvdConfigModel.fromText(
        'avd.ini.displayname=Medium Phone\n'
        'abi.type = x86_64\n'
        'PlayStore.enabled=true\n'
        'target=android-37.2\n',
      );

      expect(config.valueOf('avd.ini.displayname'), 'Medium Phone');
      expect(config.valueOf('abi.type'), 'x86_64');
      expect(config.apiLevel, 37);
    },
  );

  test('given no target then the API level comes from the image folder', () {
    final config = AvdConfigModel.fromText(
      'image.sysdir.1=system-images/android-31/google_apis/x86_64/',
    );

    expect(config.apiLevel, 31);
  });
}
