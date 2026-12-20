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
    bool keepsRunningInBackground, {
    required TrayMenuEntity trayMenu,
  }) async {
    settings.set(
      LinuxGamingSettings.keepsRunningInBackground,
      keepsRunningInBackground,
    );

    final trayResult = keepsRunningInBackground
        ? await trayRepository.keepRunning(trayMenu)
        : await trayRepository.stopKeepingRunning();

    if (trayResult.isFailure) {
      trayResult.failure.throwError();
    }
  }

  Future<void> setStartsAtLogin(bool startsAtLogin) async {
    settings.set(LinuxGamingSettings.startsAtLogin, startsAtLogin);

    final loginStartResult = await loginStartRepository.setStartsAtLogin(
      startsAtLogin,
    );

    if (loginStartResult.isFailure) {
      loginStartResult.failure.throwError();
    }
  }
}
