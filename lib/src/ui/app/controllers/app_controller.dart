import 'package:feature_settings/feature_settings.dart';

import '../../../domain/dto/entities/app/tray_menu_entity.dart';
import '../../../domain/repositories/login_start_repository.dart';
import '../../../domain/repositories/tray_repository.dart';
import '../../../domain/settings/linux_gaming_settings.dart';
import '../app_routes.dart';

class AppController {
  const AppController(
    this.settings,
    this.trayRepository,
    this.loginStartRepository, {
    required this.appRoutes,
    required this.startsInBackground,
  });

  final Settings settings;
  final TrayRepository trayRepository;
  final LoginStartRepository loginStartRepository;
  final AppRoutes appRoutes;
  final bool startsInBackground;

  Future<void> init({required TrayMenuEntity trayMenu}) async {
    final keepsRunningInBackground = settings.get(
      LinuxGamingSettings.keepsRunningInBackground,
    );

    if (keepsRunningInBackground) {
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

    final shouldHideWindow =
        startsInBackground && trayRepository.hidesOnExitRequest;

    if (shouldHideWindow) {
      final hideResult = await trayRepository.hideWindow();

      if (hideResult.isFailure) {
        hideResult.failure.throwError();
      }
    }
  }

  Future<bool> hideInsteadOfQuitting() async {
    if (trayRepository.hidesOnExitRequest == false) {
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
