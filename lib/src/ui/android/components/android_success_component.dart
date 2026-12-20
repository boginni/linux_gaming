import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

import '../../../domain/dto/entities/android/android_environment_kind_enum.dart';
import '../../../domain/dto/entities/android/android_environment_entity.dart';
import '../../../domain/dto/entities/android/found_android_environments_entity.dart';
import 'android_environment_tile.dart';
import 'android_kind_group_component.dart';
import 'setup_commands_component.dart';

class AndroidSuccessComponent extends StatelessWidget {
  const AndroidSuccessComponent({
    super.key,
    required this.foundEnvironments,
    required this.onCopyCommand,
    required this.onOpenLink,
    required this.startingEnvironmentIds,
    required this.runningEnvironmentIds,
    required this.stoppingEnvironmentIds,
    required this.countdownSecondsByEnvironmentId,
    required this.onStartEnvironment,
    required this.onCancelStart,
    required this.onStopEnvironment,
    required this.onForceStopEnvironment,
    required this.onEditEmulatorLaunchOptions,
    required this.onShowEmulatorScreen,
  });

  final FoundAndroidEnvironmentsEntity foundEnvironments;
  final ValueChanged<String> onCopyCommand;
  final ValueChanged<String> onOpenLink;
  final Set<String> startingEnvironmentIds;
  final Set<String> runningEnvironmentIds;
  final Set<String> stoppingEnvironmentIds;
  final Map<String, int> countdownSecondsByEnvironmentId;
  final ValueChanged<AndroidEnvironmentEntity> onStartEnvironment;
  final ValueChanged<String> onCancelStart;
  final ValueChanged<AndroidEnvironmentEntity> onStopEnvironment;
  final ValueChanged<AndroidEnvironmentEntity> onForceStopEnvironment;
  final ValueChanged<AndroidEnvironmentEntity> onEditEmulatorLaunchOptions;
  final ValueChanged<AndroidEnvironmentEntity> onShowEmulatorScreen;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final emulatorDevices = foundEnvironments.ofKind(
      AndroidEnvironmentKindEnum.emulator,
    );
    final waydroidEnvironments = foundEnvironments.ofKind(
      AndroidEnvironmentKindEnum.waydroid,
    );

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        AndroidKindGroupComponent(
          title: l10n.android_emulator,
          description: l10n.android_emulator_description,
          missingMessage: foundEnvironments.hasAndroidSdk
              ? l10n.no_virtual_devices_yet
              : l10n.the_android_sdk_was_not_found,
          setupCommands: emulatorDevices.isEmpty
              ? SetupCommandsComponent(
                  commands: foundEnvironments.emulatorSetupCommands,
                  onCopyCommand: onCopyCommand,
                  onOpenLink: onOpenLink,
                )
              : null,
          children: [
            for (final device in emulatorDevices)
              AndroidEnvironmentTile(
                environment: device,
                countdownSeconds: countdownSecondsByEnvironmentId[device.id],
                isStarting: startingEnvironmentIds.contains(device.id),
                isStopping: stoppingEnvironmentIds.contains(device.id),
                isRunning: runningEnvironmentIds.contains(device.id),
                onStart: () => onStartEnvironment(device),
                onCancelStart: () => onCancelStart(device.id),
                onStop: () => onStopEnvironment(device),
                onForceStop: () => onForceStopEnvironment(device),
                onEditLaunchOptions: () => onEditEmulatorLaunchOptions(device),
                onShowScreen: () => onShowEmulatorScreen(device),
              ),
          ],
        ),
        AndroidKindGroupComponent(
          title: l10n.waydroid,
          description: l10n.waydroid_description,
          missingMessage: l10n.waydroid_is_not_installed,
          setupCommands: foundEnvironments.isWaydroidInstalled
              ? null
              : SetupCommandsComponent(
                  commands: foundEnvironments.waydroidSetupCommands,
                  onCopyCommand: onCopyCommand,
                  onOpenLink: onOpenLink,
                ),
          children: [
            for (final container in waydroidEnvironments)
              AndroidEnvironmentTile(
                environment: container,
                countdownSeconds: countdownSecondsByEnvironmentId[container.id],
                isStarting: startingEnvironmentIds.contains(container.id),
                isStopping: stoppingEnvironmentIds.contains(container.id),
                isRunning: runningEnvironmentIds.contains(container.id),
                onStart: () => onStartEnvironment(container),
                onCancelStart: () => onCancelStart(container.id),
                onStop: () => onStopEnvironment(container),
                onForceStop: () => onForceStopEnvironment(container),
                onEditLaunchOptions: null,
                onShowScreen: null,
              ),
          ],
        ),
      ],
    );
  }
}
