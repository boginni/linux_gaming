import 'emulator_gpu_mode_enum.dart';

class EmulatorLaunchOptionsEntity {
  const EmulatorLaunchOptionsEntity({
    this.gpuMode = EmulatorGpuModeEnum.host,
    this.memoryMegabytes,
    this.cpuCores,
    this.startsFromColdBoot = false,
    this.savesStateOnExit = true,
    this.showsBootAnimation = false,
    this.playsAudio = true,
    this.extraArguments = '',
  });

  final EmulatorGpuModeEnum gpuMode;
  final int? memoryMegabytes;
  final int? cpuCores;
  final bool startsFromColdBoot;
  final bool savesStateOnExit;
  final bool showsBootAnimation;
  final bool playsAudio;
  final String extraArguments;
}
