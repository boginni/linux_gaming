import 'package:app_l10n/app_l10n.dart';
import 'package:feature_settings_components/feature_settings_components.dart';
import 'package:flutter/material.dart';

class RunnersSettingsComponent extends StatelessWidget {
  const RunnersSettingsComponent({
    super.key,
    required this.findsRunnersAtStartup,
    required this.onFindsRunnersAtStartupChanged,
  });

  final bool findsRunnersAtStartup;
  final ValueChanged<bool> onFindsRunnersAtStartupChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return SettingsGroupComponent(
      children: [
        SwitchSettingTile(
          title: l10n.find_runners_at_startup,
          subtitle: l10n.looks_again_each_time_app_opens,
          icon: Icons.search,
          value: findsRunnersAtStartup,
          onChanged: onFindsRunnersAtStartupChanged,
        ),
      ],
    );
  }
}
