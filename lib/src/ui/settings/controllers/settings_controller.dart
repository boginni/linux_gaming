import 'package:feature_settings/feature_settings.dart';

import '../../../domain/dto/entities/app/tray_menu_entity.dart';
import '../../../domain/repositories/login_start_repository.dart';
import '../../../domain/repositories/tray_repository.dart';
import '../../../domain/settings/linux_gaming_settings.dart';
import 'settings_store.dart';

class SettingsController {
  const SettingsController(
    this.settings,
    this.trayRepository,
    this.loginStartRepository, {
    required this.store,
  });

  final Settings settings;
  final TrayRepository trayRepository;
  final LoginStartRepository loginStartRepository;
  final SettingsStore store;

  void selectSection(String section) {
    store.selectedSection = section;
  }

  void setThemeMode(ThemeModeEnum themeMode) =>
      settings.set(AppearanceSettings.themeMode, themeMode);

  void setLanguage(String? language) =>
      settings.set(AppearanceSettings.language, language);

  Future<void> setKeepsRunningInBackground(
    bool shouldKeepRunningInBackground, {
    required TrayMenuEntity trayMenu,
  }) async {
    settings.set(
      LinuxGamingSettings.keepsRunningInBackground,
      shouldKeepRunningInBackground,
    );

    final trayResult = shouldKeepRunningInBackground
        ? await trayRepository.keepRunning(trayMenu)
        : await trayRepository.stopKeepingRunning();

    if (trayResult.isFailure) {
      trayResult.failure.throwError();
    }
  }

  void setFindsRunnersAtStartup(bool shouldFindRunnersAtStartup) {
    settings.set(
      LinuxGamingSettings.findsRunnersAtStartup,
      shouldFindRunnersAtStartup,
    );
  }

  Future<void> setStartsAtLogin(bool shouldStartAtLogin) async {
    settings.set(LinuxGamingSettings.startsAtLogin, shouldStartAtLogin);

    final loginStartResult = await loginStartRepository.setStartsAtLogin(
      shouldStartAtLogin,
    );

    if (loginStartResult.isFailure) {
      loginStartResult.failure.throwError();
    }
  }
}
