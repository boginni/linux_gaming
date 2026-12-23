import 'package:feature_settings/feature_settings.dart';

class LinuxGamingSettings extends SettingsPlugin {
  const LinuxGamingSettings();

  static const keepsRunningInBackground = BoolSettingEntity(
    'keepsRunningInBackground',
    defaultValue: true,
  );

  static const startsAtLogin = BoolSettingEntity(
    'startsAtLogin',
    defaultValue: false,
  );

  static const findsRunnersAtStartup = BoolSettingEntity(
    'findsRunnersAtStartup',
    defaultValue: true,
  );

  static const gamesFolder = OptionalTextSettingEntity('gamesFolder');

  @override
  List<SettingEntity<Object?>> get settings => const [
    keepsRunningInBackground,
    startsAtLogin,
    findsRunnersAtStartup,
    gamesFolder,
  ];
}
