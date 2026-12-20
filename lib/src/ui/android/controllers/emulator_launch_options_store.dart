import 'package:flutter/widgets.dart';

import '../../../domain/dto/entities/android/emulator_gpu_mode_enum.dart';

class EmulatorLaunchOptionsStore extends ChangeNotifier {
  EmulatorGpuModeEnum _gpuMode = EmulatorGpuModeEnum.host;
  bool _startsFromColdBoot = false;
  bool _savesStateOnExit = true;
  bool _showsBootAnimation = false;
  bool _playsAudio = true;

  final memoryMegabytes = TextEditingController();
  final cpuCores = TextEditingController();
  final extraArguments = TextEditingController();

  EmulatorGpuModeEnum get gpuMode => _gpuMode;

  set gpuMode(EmulatorGpuModeEnum gpuMode) {
    _gpuMode = gpuMode;
    notifyListeners();
  }

  bool get startsFromColdBoot => _startsFromColdBoot;

  set startsFromColdBoot(bool shouldStartFromColdBoot) {
    _startsFromColdBoot = shouldStartFromColdBoot;
    notifyListeners();
  }

  bool get savesStateOnExit => _savesStateOnExit;

  set savesStateOnExit(bool shouldSaveStateOnExit) {
    _savesStateOnExit = shouldSaveStateOnExit;
    notifyListeners();
  }

  bool get showsBootAnimation => _showsBootAnimation;

  set showsBootAnimation(bool shouldShowBootAnimation) {
    _showsBootAnimation = shouldShowBootAnimation;
    notifyListeners();
  }

  bool get playsAudio => _playsAudio;

  set playsAudio(bool shouldPlayAudio) {
    _playsAudio = shouldPlayAudio;
    notifyListeners();
  }

  @override
  void dispose() {
    memoryMegabytes.dispose();
    cpuCores.dispose();
    extraArguments.dispose();
    super.dispose();
  }
}
