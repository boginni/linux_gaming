import 'dart:convert';

import '../../../domain/dto/entities/android/emulator_gpu_mode_enum.dart';
import '../../../domain/dto/entities/android/emulator_launch_options_entity.dart';
import 'launch_command_model.dart';

class EmulatorLaunchOptionsModel {
  const EmulatorLaunchOptionsModel(this.launchOptions);

  final EmulatorLaunchOptionsEntity launchOptions;

  factory EmulatorLaunchOptionsModel.fromJson(
    Map<String, dynamic> optionsJson,
  ) {
    const defaults = EmulatorLaunchOptionsEntity();
    final gpuModeName = optionsJson['gpuMode'] as String?;
    final gpuMode = EmulatorGpuModeEnum.values
        .where((gpuMode) => gpuMode.name == gpuModeName)
        .firstOrNull;

    return EmulatorLaunchOptionsModel(
      EmulatorLaunchOptionsEntity(
        gpuMode: gpuMode ?? defaults.gpuMode,
        memoryMegabytes: optionsJson['memoryMegabytes'] as int?,
        cpuCores: optionsJson['cpuCores'] as int?,
        startsFromColdBoot:
            optionsJson['startsFromColdBoot'] as bool? ??
            defaults.startsFromColdBoot,
        savesStateOnExit:
            optionsJson['savesStateOnExit'] as bool? ??
            defaults.savesStateOnExit,
        showsBootAnimation:
            optionsJson['showsBootAnimation'] as bool? ??
            defaults.showsBootAnimation,
        playsAudio: optionsJson['playsAudio'] as bool? ?? defaults.playsAudio,
        extraArguments:
            optionsJson['extraArguments'] as String? ?? defaults.extraArguments,
      ),
    );
  }

  static Map<String, EmulatorLaunchOptionsEntity> mapFromJsonText(
    String optionsJsonText,
  ) {
    final optionsByDeviceJson =
        jsonDecode(optionsJsonText) as Map<String, dynamic>;

    return optionsByDeviceJson.map(
      (environmentId, optionsJson) => MapEntry(
        environmentId,
        EmulatorLaunchOptionsModel.fromJson(
          optionsJson as Map<String, dynamic>,
        ).launchOptions,
      ),
    );
  }

  static String mapToJsonText(
    Map<String, EmulatorLaunchOptionsEntity> optionsByEnvironmentId,
  ) => jsonEncode(
    optionsByEnvironmentId.map(
      (environmentId, launchOptions) => MapEntry(
        environmentId,
        EmulatorLaunchOptionsModel(launchOptions).toJson(),
      ),
    ),
  );

  Map<String, dynamic> toJson() => {
    'gpuMode': launchOptions.gpuMode.name,
    'memoryMegabytes': ?launchOptions.memoryMegabytes,
    'cpuCores': ?launchOptions.cpuCores,
    'startsFromColdBoot': launchOptions.startsFromColdBoot,
    'savesStateOnExit': launchOptions.savesStateOnExit,
    'showsBootAnimation': launchOptions.showsBootAnimation,
    'playsAudio': launchOptions.playsAudio,
    'extraArguments': launchOptions.extraArguments,
  };

  List<String> get emulatorArguments {
    final memoryMegabytes = launchOptions.memoryMegabytes;
    final cpuCores = launchOptions.cpuCores;
    final gpuModeArgument = switch (launchOptions.gpuMode) {
      EmulatorGpuModeEnum.automatic => 'auto',
      EmulatorGpuModeEnum.host => 'host',
      EmulatorGpuModeEnum.software => 'swiftshader_indirect',
    };

    return [
      '-gpu',
      gpuModeArgument,
      if (memoryMegabytes != null) ...['-memory', '$memoryMegabytes'],
      if (cpuCores != null) ...['-cores', '$cpuCores'],
      if (launchOptions.startsFromColdBoot) '-no-snapshot-load',
      if (launchOptions.savesStateOnExit == false) '-no-snapshot-save',
      if (launchOptions.showsBootAnimation == false) '-no-boot-anim',
      if (launchOptions.playsAudio == false) '-no-audio',
      ...LaunchCommandModel.splitLaunchArguments(launchOptions.extraArguments),
    ];
  }
}
