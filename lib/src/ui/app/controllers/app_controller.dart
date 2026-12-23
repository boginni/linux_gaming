import 'dart:async';

import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:feature_settings/feature_settings.dart';

import '../../../domain/dto/entities/app/tray_menu_entity.dart';
import '../../../domain/repositories/login_start_repository.dart';
import '../../../domain/repositories/runner_repository.dart';
import '../../../domain/repositories/tray_repository.dart';
import '../../../domain/settings/linux_gaming_settings.dart';
import '../app_routes.dart';

class AppController {
  const AppController(
    this.settings,
    this.trayRepository,
    this.loginStartRepository,
    this.runnerRepository, {
    required this.appRoutes,
    required this.startsInBackground,
  });

  final Settings settings;
  final TrayRepository trayRepository;
  final LoginStartRepository loginStartRepository;
  final RunnerRepository runnerRepository;
  final AppRoutes appRoutes;
  final bool startsInBackground;

  Future<void> init({required TrayMenuEntity trayMenu}) async {
    final shouldKeepRunningInBackground = settings.get(
      LinuxGamingSettings.keepsRunningInBackground,
    );

    if (shouldKeepRunningInBackground) {
      final trayResult = await trayRepository.keepRunning(trayMenu);

      if (trayResult.isFailure) {
        trayResult.failure.throwError();
      }
    }

    final loginStartResult = await loginStartRepository.setStartsAtLogin(
      settings.get(LinuxGamingSettings.startsAtLogin),
    );

    if (loginStartResult.isFailure) {
      loginStartResult.failure.throwError();
    }

    if (startsInBackground) {
      await hideInsteadOfQuitting();
    }

    unawaited(findRunnersIfAsked());
  }

  Future<void> findRunnersIfAsked() async {
    final shouldFindRunners = settings.get(
      LinuxGamingSettings.findsRunnersAtStartup,
    );

    if (shouldFindRunners == false) {
      return;
    }

    final runnersResult = await runnerRepository.findRunners();
    final isOnAnotherPlatform =
        runnersResult.isFailure &&
        runnersResult.failure is UnsupportedPlatformFailure;

    if (isOnAnotherPlatform) {
      return;
    }

    if (runnersResult.isFailure) {
      runnersResult.failure.throwError();
    }
  }

  Future<bool> hideInsteadOfQuitting() async {
    final hidesOnExitRequestResult = await trayRepository.hidesOnExitRequest();

    if (hidesOnExitRequestResult.isFailure) {
      hidesOnExitRequestResult.failure.throwError();
    }

    if (hidesOnExitRequestResult.success == false) {
      return false;
    }

    final hideResult = await trayRepository.hideWindow();

    if (hideResult.isFailure) {
      hideResult.failure.throwError();
    }

    return true;
  }

  Future<void> saveSettings() => settings.flush();
}
