import 'package:flutter_test/flutter_test.dart';
import 'package:linux_gaming/src/domain/dto/entities/android/android_environment_entity.dart';
import 'package:linux_gaming/src/domain/dto/entities/android/android_environment_kind_enum.dart';
import 'package:linux_gaming/src/domain/dto/entities/android/android_environment_warning_enum.dart';
import 'package:linux_gaming/src/domain/dto/entities/android/apk_info_entity.dart';

AndroidEnvironmentEntity environment(
  String id, {
  int? apiLevel,
  bool hasPlayStore = false,
  AndroidEnvironmentKindEnum kind = AndroidEnvironmentKindEnum.emulator,
}) => AndroidEnvironmentEntity(
  id: id,
  name: id,
  kind: kind,
  abis: const ['x86_64'],
  hasPlayStore: hasPlayStore,
  apiLevel: apiLevel,
);

void main() {
  const armOnlyGame = ApkInfoEntity(
    packageName: 'com.game',
    abis: ['arm64-v8a'],
    usesPlayServices: true,
    minSdk: 26,
  );

  test('given an environment older than minSdk then it cannot run it', () {
    expect(armOnlyGame.canRunOn(environment('old', apiLevel: 25)), isFalse);
    expect(armOnlyGame.canRunOn(environment('new', apiLevel: 26)), isTrue);
  });

  test('given an unknown API level then it is not ruled out', () {
    expect(armOnlyGame.canRunOn(environment('waydroid')), isTrue);
  });

  test(
    'given ARM-only code and Play Services then both are warned about',
    () {
      expect(armOnlyGame.warningsOn(environment('plain', apiLevel: 30)), [
        AndroidEnvironmentWarningEnum.needsArmTranslation,
        AndroidEnvironmentWarningEnum.lacksPlayServices,
      ]);
    },
  );

  test(
    'given every environment has a warning then the first one able to run it is recommended',
    () {
      final recommended = armOnlyGame.recommendedEnvironmentIn([
        environment('too-old', apiLevel: 21, hasPlayStore: true),
        environment('plain', apiLevel: 34),
        environment('with-play', apiLevel: 34, hasPlayStore: true),
      ]);

      expect(recommended?.id, 'plain');
    },
  );

  test(
    'given no environment without warnings then the first runnable one is recommended',
    () {
      const playGame = ApkInfoEntity(
        packageName: 'com.game',
        abis: [],
        usesPlayServices: true,
      );

      final recommended = playGame.recommendedEnvironmentIn([
        environment('plain', apiLevel: 34),
        environment('with-play', apiLevel: 34, hasPlayStore: true),
      ]);

      expect(recommended?.id, 'with-play');
    },
  );
}
