import 'package:flutter_test/flutter_test.dart';
import 'package:linux_gaming/src/domain/dto/entities/android/setup_step_enum.dart';
import 'package:linux_gaming/src/external/dto/models/android_setup_commands_model.dart';
import 'package:linux_gaming/src/external/dto/models/linux_distribution_family_enum.dart';
import 'package:linux_gaming/src/external/dto/models/os_release_model.dart';

void main() {
  test('given the os-release of Ubuntu then it is in the Debian family', () {
    final osRelease = OsReleaseModel.fromText(
      'NAME="Ubuntu"\nID=ubuntu\nID_LIKE=debian\nVERSION_ID="26.04"\n',
    );

    expect(osRelease.family, LinuxDistributionFamilyEnum.debian);
  });

  test('given an unknown distribution then it is other', () {
    expect(
      OsReleaseModel.fromText('ID=gentoo\n').family,
      LinuxDistributionFamilyEnum.other,
    );
  });

  test(
    'given Debian when listing Waydroid steps then the guide comes first and apt installs it',
    () {
      const setupCommands = AndroidSetupCommandsModel(
        distributionFamily: LinuxDistributionFamilyEnum.debian,
      );
      final waydroidCommands = setupCommands.waydroidCommands;

      expect(waydroidCommands.first.step, SetupStepEnum.readTheGuide);
      expect(waydroidCommands.first.isLink, isTrue);
      expect(
        waydroidCommands.map((command) => command.step),
        containsAllInOrder([
          SetupStepEnum.addWaydroidRepository,
          SetupStepEnum.installWaydroid,
          SetupStepEnum.initializeWaydroid,
          SetupStepEnum.startWaydroidService,
        ]),
      );
      expect(
        waydroidCommands
            .where((command) => command.step == SetupStepEnum.installWaydroid)
            .single
            .needsRoot,
        isTrue,
      );
    },
  );

  test(
    'given the command-line tools of the SDK then the emulator steps use their paths',
    () {
      const setupCommands = AndroidSetupCommandsModel(
        distributionFamily: LinuxDistributionFamilyEnum.debian,
        sdkManagerBinary: '/sdk/cmdline-tools/latest/bin/sdkmanager',
        avdManagerBinary: '/sdk/cmdline-tools/latest/bin/avdmanager',
      );

      expect(
        setupCommands.emulatorCommands.map((command) => command.step),
        [SetupStepEnum.downloadSystemImage, SetupStepEnum.createVirtualDevice],
      );
      expect(
        setupCommands.emulatorCommands.first.command,
        startsWith('"/sdk/cmdline-tools/latest/bin/sdkmanager"'),
      );
    },
  );

  test('given no SDK then the only emulator step is Android Studio', () {
    const setupCommands = AndroidSetupCommandsModel(
      distributionFamily: LinuxDistributionFamilyEnum.arch,
    );

    expect(
      setupCommands.emulatorCommands.single.step,
      SetupStepEnum.installAndroidStudio,
    );
  });
}
