import '../../../domain/dto/entities/android/emulator_gpu_mode_enum.dart';
import '../../../domain/dto/entities/android/emulator_launch_options_entity.dart';
import '../../../domain/repositories/android_environment_repository.dart';
import 'emulator_launch_options_store.dart';

class EmulatorLaunchOptionsController {
  const EmulatorLaunchOptionsController(this.repository, {required this.store});

  final AndroidEnvironmentRepository repository;
  final EmulatorLaunchOptionsStore store;

  Future<void> loadOptions(String environmentId) async {
    final optionsResult = await repository.getEmulatorLaunchOptions(
      environmentId,
    );

    if (optionsResult.isFailure) {
      optionsResult.failure.throwError();
    }

    final launchOptions = optionsResult.success;

    store.gpuMode = launchOptions.gpuMode;
    store.memoryMegabytes.text = '${launchOptions.memoryMegabytes ?? ''}';
    store.cpuCores.text = '${launchOptions.cpuCores ?? ''}';
    store.startsFromColdBoot = launchOptions.startsFromColdBoot;
    store.savesStateOnExit = launchOptions.savesStateOnExit;
    store.showsBootAnimation = launchOptions.showsBootAnimation;
    store.playsAudio = launchOptions.playsAudio;
    store.extraArguments.text = launchOptions.extraArguments;
  }

  Future<void> saveOptions(String environmentId) async {
    final saveResult = await repository.saveEmulatorLaunchOptions(
      environmentId,
      EmulatorLaunchOptionsEntity(
        gpuMode: store.gpuMode,
        memoryMegabytes: int.tryParse(store.memoryMegabytes.text.trim()),
        cpuCores: int.tryParse(store.cpuCores.text.trim()),
        startsFromColdBoot: store.startsFromColdBoot,
        savesStateOnExit: store.savesStateOnExit,
        showsBootAnimation: store.showsBootAnimation,
        playsAudio: store.playsAudio,
        extraArguments: store.extraArguments.text.trim(),
      ),
    );

    if (saveResult.isFailure) {
      saveResult.failure.throwError();
    }
  }

  void chooseGpuMode(EmulatorGpuModeEnum gpuMode) {
    store.gpuMode = gpuMode;
  }

  void chooseToStartFromColdBoot(bool shouldStartFromColdBoot) {
    store.startsFromColdBoot = shouldStartFromColdBoot;
  }

  void chooseToSaveStateOnExit(bool shouldSaveStateOnExit) {
    store.savesStateOnExit = shouldSaveStateOnExit;
  }

  void chooseToShowBootAnimation(bool shouldShowBootAnimation) {
    store.showsBootAnimation = shouldShowBootAnimation;
  }

  void chooseToPlayAudio(bool shouldPlayAudio) {
    store.playsAudio = shouldPlayAudio;
  }
}
