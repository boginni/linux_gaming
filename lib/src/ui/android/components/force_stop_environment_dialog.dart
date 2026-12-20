import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

class ForceStopEnvironmentDialog extends StatelessWidget {
  const ForceStopEnvironmentDialog({
    super.key,
    required this.environmentName,
  });

  final String environmentName;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colorScheme = Theme.of(context).colorScheme;

    return AlertDialog(
      icon: Icon(Icons.power_settings_new, color: colorScheme.error),
      title: Text(l10n.force_stop_x(environmentName)),
      content: Text(l10n.force_stop_closes_it_at_once),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: Text(l10n.cancel),
        ),
        FilledButton(
          style: FilledButton.styleFrom(
            backgroundColor: colorScheme.error,
            foregroundColor: colorScheme.onError,
          ),
          onPressed: () => Navigator.of(context).pop(true),
          child: Text(l10n.force_stop),
        ),
      ],
    );
  }
}
