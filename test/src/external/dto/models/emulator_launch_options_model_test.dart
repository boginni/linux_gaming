import 'package:flutter_test/flutter_test.dart';
import 'package:linux_gaming/src/domain/dto/entities/android/emulator_gpu_mode_enum.dart';
import 'package:linux_gaming/src/domain/dto/entities/android/emulator_launch_options_entity.dart';
import 'package:linux_gaming/src/external/dto/models/emulator_launch_options_model.dart';

void main() {
  test(
    'given the default options when building emulator arguments then it uses the graphics card and skips the boot animation',
    () {
      expect(
        const EmulatorLaunchOptionsModel(
          EmulatorLaunchOptionsEntity(),
        ).emulatorArguments,
        ['-gpu', 'host', '-no-boot-anim'],
      );
    },
  );

  test(
    'given every option changed when building emulator arguments then each becomes its flag',
    () {
      expect(
        const EmulatorLaunchOptionsModel(
          EmulatorLaunchOptionsEntity(
            gpuMode: EmulatorGpuModeEnum.software,
            memoryMegabytes: 4096,
            cpuCores: 4,
            startsFromColdBoot: true,
            savesStateOnExit: false,
            showsBootAnimation: true,
            playsAudio: false,
            extraArguments: '-netdelay none',
          ),
        ).emulatorArguments,
        [
          '-gpu',
          'swiftshader_indirect',
          '-memory',
          '4096',
          '-cores',
          '4',
          '-no-snapshot-load',
          '-no-snapshot-save',
          '-no-audio',
          '-netdelay',
          'none',
        ],
      );
    },
  );

  test(
    'given options for two devices when saved and read back then each keeps its own',
    () {
      final readBack = EmulatorLaunchOptionsModel.mapFromJsonText(
        EmulatorLaunchOptionsModel.mapToJsonText({
          'emulator:Phone': const EmulatorLaunchOptionsEntity(cpuCores: 2),
          'emulator:Tablet': const EmulatorLaunchOptionsEntity(
            gpuMode: EmulatorGpuModeEnum.automatic,
          ),
        }),
      );

      expect(readBack['emulator:Phone']?.cpuCores, 2);
      expect(
        readBack['emulator:Tablet']?.gpuMode,
        EmulatorGpuModeEnum.automatic,
      );
      expect(readBack['emulator:Tablet']?.cpuCores, isNull);
    },
  );
}
