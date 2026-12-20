import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

import '../../../domain/dto/entities/android/emulator_gpu_mode_enum.dart';
import '../controllers/emulator_launch_options_store.dart';
import 'emulator_boot_choices_widget.dart';
import 'emulator_resource_fields_widget.dart';

class EmulatorLaunchOptionsDialog extends StatelessWidget {
  const EmulatorLaunchOptionsDialog({
    super.key,
    required this.deviceName,
    required this.isRunning,
    required this.store,
    required this.onGpuModeChanged,
    required this.onStartsFromColdBootChanged,
    required this.onSavesStateOnExitChanged,
    required this.onShowsBootAnimationChanged,
    required this.onPlaysAudioChanged,
    required this.onSave,
  });

  final String deviceName;
  final bool isRunning;
  final EmulatorLaunchOptionsStore store;
  final ValueChanged<EmulatorGpuModeEnum> onGpuModeChanged;
  final ValueChanged<bool> onStartsFromColdBootChanged;
  final ValueChanged<bool> onSavesStateOnExitChanged;
  final ValueChanged<bool> onShowsBootAnimationChanged;
  final ValueChanged<bool> onPlaysAudioChanged;
  final VoidCallback onSave;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final textTheme = Theme.of(context).textTheme;

    return ListenableBuilder(
      listenable: store,
      builder: (context, child) {
        return AlertDialog(
          title: Text(l10n.launch_options_for_x(deviceName)),
          content: SizedBox(
            width: 560,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  isRunning
                      ? l10n.x_is_running_options_apply_next_start(deviceName)
                      : l10n.used_the_next_time_the_device_starts,
                  style: textTheme.bodySmall,
                ),
                const SizedBox(height: 16),
                Text(l10n.graphics, style: textTheme.titleSmall),
                const SizedBox(height: 8),
                SegmentedButton<EmulatorGpuModeEnum>(
                  segments: [
                    ButtonSegment(
                      value: EmulatorGpuModeEnum.host,
                      label: Text(l10n.graphics_card),
                    ),
                    ButtonSegment(
                      value: EmulatorGpuModeEnum.automatic,
                      label: Text(l10n.automatic),
                    ),
                    ButtonSegment(
                      value: EmulatorGpuModeEnum.software,
                      label: Text(l10n.software),
                    ),
                  ],
                  selected: {store.gpuMode},
                  onSelectionChanged: (selectedModes) {
                    onGpuModeChanged(selectedModes.first);
                  },
                ),
                const SizedBox(height: 16),
                EmulatorResourceFieldsWidget(
                  memoryMegabytes: store.memoryMegabytes,
                  cpuCores: store.cpuCores,
                ),
                const SizedBox(height: 8),
                EmulatorBootChoicesWidget(
                  startsFromColdBoot: store.startsFromColdBoot,
                  savesStateOnExit: store.savesStateOnExit,
                  showsBootAnimation: store.showsBootAnimation,
                  playsAudio: store.playsAudio,
                  onStartsFromColdBootChanged: onStartsFromColdBootChanged,
                  onSavesStateOnExitChanged: onSavesStateOnExitChanged,
                  onShowsBootAnimationChanged: onShowsBootAnimationChanged,
                  onPlaysAudioChanged: onPlaysAudioChanged,
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: store.extraArguments,
                  style: const TextStyle(fontFamily: 'monospace'),
                  decoration: InputDecoration(
                    labelText: l10n.extra_emulator_arguments,
                    hintText: '-no-window -netdelay none',
                    isDense: true,
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(l10n.cancel),
            ),
            FilledButton(
              onPressed: () {
                onSave();
                Navigator.of(context).pop();
              },
              child: Text(l10n.save),
            ),
          ],
        );
      },
    );
  }
}
