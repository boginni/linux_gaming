import 'package:app_l10n/app_l10n.dart';
import 'package:feature_settings/feature_settings.dart';
import 'package:feature_settings_components/feature_settings_components.dart';
import 'package:flutter/material.dart';

import '../../../domain/settings/linux_gaming_settings.dart';
import '../../app/extensions/tray_menu_extension.dart';
import '../components/appearance_settings_component.dart';
import '../components/background_settings_component.dart';
import '../components/runners_settings_component.dart';
import '../components/settings_failure_component.dart';
import '../controllers/settings_controller.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({
    super.key,
    required this.controller,
  });

  final SettingsController controller;

  Settings get settings => controller.settings;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(context.l10n.settings),
      ),
      body: StreamBuilder(
        stream: settings.changes,
        builder: (context, snapshot) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (settings.failure != null) const SettingsFailureComponent(),
              Expanded(
                child: ListenableBuilder(
                  listenable: controller.store,
                  builder: (context, child) {
                    return SettingsAdaptiveView(
                      selectedId: controller.store.selectedSection,
                      onSelect: controller.selectSection,
                      sections: _settingsSections(context),
                    );
                  },
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  List<SettingsSectionEntity> _settingsSections(BuildContext context) {
    return [
      SettingsSectionEntity(
        id: 'background',
        title: context.l10n.background,
        icon: Icons.inventory_2_outlined,
        children: [
          BackgroundSettingsComponent(
            keepsRunningInBackground: settings.get(
              LinuxGamingSettings.keepsRunningInBackground,
            ),
            startsAtLogin: settings.get(LinuxGamingSettings.startsAtLogin),
            onKeepsRunningInBackgroundChanged: (shouldKeepRunningInBackground) {
              controller.setKeepsRunningInBackground(
                shouldKeepRunningInBackground,
                trayMenu: context.trayMenu,
              );
            },
            onStartsAtLoginChanged: controller.setStartsAtLogin,
          ),
        ],
      ),
      SettingsSectionEntity(
        id: 'runners',
        title: context.l10n.runners,
        icon: Icons.sports_esports_outlined,
        children: [
          RunnersSettingsComponent(
            findsRunnersAtStartup: settings.get(
              LinuxGamingSettings.findsRunnersAtStartup,
            ),
            onFindsRunnersAtStartupChanged: controller.setFindsRunnersAtStartup,
          ),
        ],
      ),
      SettingsSectionEntity(
        id: 'appearance',
        title: context.l10n.appearance,
        icon: Icons.palette_outlined,
        children: [
          AppearanceSettingsComponent(
            themeMode: settings.get(AppearanceSettings.themeMode),
            language: settings.get(AppearanceSettings.language),
            onThemeModeChanged: controller.setThemeMode,
            onLanguageChanged: controller.setLanguage,
          ),
        ],
      ),
    ];
  }
}
