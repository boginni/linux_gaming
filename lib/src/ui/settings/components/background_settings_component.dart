import 'package:app_l10n/app_l10n.dart';
import 'package:feature_settings_components/feature_settings_components.dart';
import 'package:flutter/material.dart';

class BackgroundSettingsComponent extends StatelessWidget {
  const BackgroundSettingsComponent({
    super.key,
    required this.keepsRunningInBackground,
    required this.startsAtLogin,
    required this.onKeepsRunningInBackgroundChanged,
    required this.onStartsAtLoginChanged,
  });

  final bool keepsRunningInBackground;
  final bool startsAtLogin;
  final ValueChanged<bool> onKeepsRunningInBackgroundChanged;
  final ValueChanged<bool> onStartsAtLoginChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return SettingsGroupComponent(
      children: [
        SwitchSettingTile(
          title: l10n.keep_running_in_background,
          subtitle: l10n.closing_window_keeps_app_in_tray,
          icon: Icons.inventory_2_outlined,
          value: keepsRunningInBackground,
          onChanged: onKeepsRunningInBackgroundChanged,
        ),
        SwitchSettingTile(
          title: l10n.start_at_login,
          subtitle: l10n.opens_in_tray_when_you_log_in,
          icon: Icons.power_settings_new,
          value: startsAtLogin,
          onChanged: onStartsAtLoginChanged,
        ),
      ],
    );
  }
}
