import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

class RemoveRunnerCopyDialog extends StatelessWidget {
  const RemoveRunnerCopyDialog({
    super.key,
    required this.runnerName,
  });

  final String runnerName;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return AlertDialog(
      title: Text(l10n.remove_the_copy_of_x(runnerName)),
      content: Text(l10n.only_the_app_folder_copy_is_deleted),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: Text(l10n.cancel),
        ),
        FilledButton(
          onPressed: () => Navigator.of(context).pop(true),
          child: Text(l10n.remove),
        ),
      ],
    );
  }
}
