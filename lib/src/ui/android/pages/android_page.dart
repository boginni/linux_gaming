import 'package:app_l10n/app_l10n.dart';
import 'package:custom_go_router/custom_go_router.dart';
import 'package:flutter/material.dart';

import '../../../domain/dto/entities/android/android_environment_entity.dart';
import '../../emulator_screen/emulator_screen_route.dart';
import '../components/android_empty_component.dart';
import '../components/emulator_launch_options_dialog.dart';
import '../components/force_stop_environment_dialog.dart';
import '../components/android_failure_component.dart';
import '../components/android_success_component.dart';
import '../controllers/android_controller.dart';
import '../controllers/android_store.dart';

class AndroidPage extends StatefulWidget {
  const AndroidPage({
    super.key,
    required this.controller,
  });

  final AndroidController controller;

  @override
  State<AndroidPage> createState() => _AndroidPageState();
}

class _AndroidPageState extends State<AndroidPage> {
  AndroidController get controller => widget.controller;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback(
      (timeStamp) {
        controller.init();
      },
    );
  }

  Future<void> _copyCommand(String command) async {
    await controller.copyCommand(command);

    if (!mounted) {
      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(context.l10n.command_copied)),
    );
  }

  Future<void> _forceStopEnvironment(
    AndroidEnvironmentEntity environment,
  ) async {
    final isConfirmed = await showDialog<bool>(
      context: context,
      builder: (context) {
        return ForceStopEnvironmentDialog(environmentName: environment.name);
      },
    );

    if (isConfirmed ?? false) {
      await controller.forceStopEnvironment(environment);
    }
  }

  void _showEmulatorScreen(AndroidEnvironmentEntity environment) {
    context.pushRoute(
      EmulatorScreenRoute(deviceName: environment.emulatorDeviceName),
    );
  }

  Future<void> _editEmulatorLaunchOptions(
    AndroidEnvironmentEntity environment,
  ) async {
    final optionsController = controller.emulatorLaunchOptionsController;

    await optionsController.loadOptions(environment.id);

    if (!mounted) {
      return;
    }

    await showDialog<void>(
      context: context,
      builder: (context) {
        return EmulatorLaunchOptionsDialog(
          deviceName: environment.name,
          isRunning: controller.store.runningEnvironmentIds.contains(
            environment.id,
          ),
          store: optionsController.store,
          onGpuModeChanged: optionsController.chooseGpuMode,
          onStartsFromColdBootChanged:
              optionsController.chooseToStartFromColdBoot,
          onSavesStateOnExitChanged: optionsController.chooseToSaveStateOnExit,
          onShowsBootAnimationChanged:
              optionsController.chooseToShowBootAnimation,
          onPlaysAudioChanged: optionsController.chooseToPlayAudio,
          onSave: () => optionsController.saveOptions(environment.id),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.android),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: FilledButton.tonalIcon(
              onPressed: controller.findEnvironments,
              icon: const Icon(Icons.search),
              label: Text(l10n.find_android_environments),
            ),
          ),
        ],
      ),
      body: ValueListenableBuilder(
        valueListenable: controller.store,
        builder: (context, state, child) {
          return switch (state) {
            AndroidStoreInitialState() => const Offstage(),
            AndroidStoreLoadingState() => const Center(
              child: CircularProgressIndicator(),
            ),
            AndroidStoreEmptyState() => AndroidEmptyComponent(
              onFindEnvironments: controller.findEnvironments,
            ),
            AndroidStoreSuccessState(:final foundEnvironments) =>
              AndroidSuccessComponent(
                foundEnvironments: foundEnvironments,
                onCopyCommand: _copyCommand,
                onOpenLink: controller.openLink,
                startingEnvironmentIds: controller.store.startingEnvironmentIds,
                runningEnvironmentIds: controller.store.runningEnvironmentIds,
                stoppingEnvironmentIds: controller.store.stoppingEnvironmentIds,
                countdownSecondsByEnvironmentId:
                    controller.store.countdownSecondsByEnvironmentId,
                onStartEnvironment: controller.startEnvironmentAfterCountdown,
                onCancelStart: controller.cancelStart,
                onStopEnvironment: controller.stopEnvironment,
                onForceStopEnvironment: _forceStopEnvironment,
                onEditEmulatorLaunchOptions: _editEmulatorLaunchOptions,
                onShowEmulatorScreen: _showEmulatorScreen,
              ),
            AndroidStoreFailureState(:final failure) => AndroidFailureComponent(
              failure: failure,
            ),
          };
        },
      ),
    );
  }
}
