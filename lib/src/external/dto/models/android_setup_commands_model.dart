import '../../../domain/dto/entities/android/setup_command_entity.dart';
import '../../../domain/dto/entities/android/setup_step_enum.dart';
import 'linux_distribution_family_enum.dart';

/// The commands a person runs to set up [waydroidCommands] or emulators.
///
/// QUIRK: Waydroid's steps follow docs.waydro.id; its Debian repository
/// script may lag behind the newest Ubuntu, hence the guide link first.
class AndroidSetupCommandsModel {
  const AndroidSetupCommandsModel({
    required this.distributionFamily,
    this.sdkManagerBinary,
    this.avdManagerBinary,
    this.systemImage = 'system-images;android-35;google_apis_playstore;x86_64',
    this.deviceName = 'Android_35',
    this.waydroidGuideUrl = 'https://docs.waydro.id/usage/install-on-desktops',
    this.androidStudioUrl = 'https://developer.android.com/studio',
  });

  final LinuxDistributionFamilyEnum distributionFamily;
  final String? sdkManagerBinary;
  final String? avdManagerBinary;
  final String systemImage;
  final String deviceName;
  final String waydroidGuideUrl;
  final String androidStudioUrl;

  List<SetupCommandEntity> get waydroidCommands => [
    SetupCommandEntity(
      step: SetupStepEnum.readTheGuide,
      command: waydroidGuideUrl,
    ),
    ...switch (distributionFamily) {
      LinuxDistributionFamilyEnum.debian => const [
        SetupCommandEntity(
          step: SetupStepEnum.addWaydroidRepository,
          command:
              'sudo apt install curl ca-certificates -y && '
              'curl -s https://repo.waydro.id | sudo bash',
        ),
        SetupCommandEntity(
          step: SetupStepEnum.installWaydroid,
          command: 'sudo apt install waydroid -y',
        ),
      ],
      LinuxDistributionFamilyEnum.fedora => const [
        SetupCommandEntity(
          step: SetupStepEnum.installWaydroid,
          command: 'sudo dnf install waydroid',
        ),
      ],
      LinuxDistributionFamilyEnum.arch => const [
        SetupCommandEntity(
          step: SetupStepEnum.installWaydroid,
          command: 'yay -S waydroid',
        ),
      ],
      LinuxDistributionFamilyEnum.other => const <SetupCommandEntity>[],
    },
    const SetupCommandEntity(
      step: SetupStepEnum.initializeWaydroid,
      command: 'sudo waydroid init -s GAPPS',
    ),
    const SetupCommandEntity(
      step: SetupStepEnum.startWaydroidService,
      command: 'sudo systemctl enable --now waydroid-container',
    ),
  ];

  List<SetupCommandEntity> get emulatorCommands {
    final sdkManagerBinary = this.sdkManagerBinary;
    final avdManagerBinary = this.avdManagerBinary;

    if (sdkManagerBinary == null || avdManagerBinary == null) {
      return [
        SetupCommandEntity(
          step: SetupStepEnum.installAndroidStudio,
          command: androidStudioUrl,
        ),
      ];
    }

    return [
      SetupCommandEntity(
        step: SetupStepEnum.downloadSystemImage,
        command: '"$sdkManagerBinary" "emulator" "$systemImage"',
      ),
      SetupCommandEntity(
        step: SetupStepEnum.createVirtualDevice,
        command:
            '"$avdManagerBinary" create avd -n $deviceName '
            '-k "$systemImage" -d pixel_7',
      ),
    ];
  }
}
