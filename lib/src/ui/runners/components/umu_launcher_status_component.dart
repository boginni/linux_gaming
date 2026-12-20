import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

class UmuLauncherStatusComponent extends StatelessWidget {
  const UmuLauncherStatusComponent({
    super.key,
    required this.umuLauncherVersion,
  });

  final String? umuLauncherVersion;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colorScheme = Theme.of(context).colorScheme;
    final umuLauncherVersion = this.umuLauncherVersion;

    if (umuLauncherVersion == null) {
      return Card(
        color: colorScheme.errorContainer,
        child: ListTile(
          leading: Icon(
            Icons.warning_amber_rounded,
            color: colorScheme.onErrorContainer,
          ),
          title: Text(
            l10n.umu_launcher_is_not_installed,
            style: TextStyle(color: colorScheme.onErrorContainer),
          ),
          subtitle: Text(
            l10n.proton_builds_need_umu_launcher,
            style: TextStyle(color: colorScheme.onErrorContainer),
          ),
        ),
      );
    }

    return Card(
      child: ListTile(
        leading: Icon(Icons.check_circle_outline, color: colorScheme.primary),
        title: Text(l10n.umu_launcher_x(umuLauncherVersion)),
      ),
    );
  }
}
