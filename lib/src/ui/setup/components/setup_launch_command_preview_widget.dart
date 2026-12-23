import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

class SetupLaunchCommandPreviewWidget extends StatelessWidget {
  const SetupLaunchCommandPreviewWidget({
    super.key,
    required this.launchCommandPreview,
    required this.onCopyLaunchCommand,
  });

  final TextEditingController launchCommandPreview;
  final VoidCallback onCopyLaunchCommand;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return ValueListenableBuilder(
      valueListenable: launchCommandPreview,
      builder: (context, previewText, child) {
        final hasCommand = previewText.text.isNotEmpty;

        return TextField(
          controller: launchCommandPreview,
          readOnly: true,
          minLines: 3,
          maxLines: 8,
          style: const TextStyle(fontFamily: 'monospace', fontSize: 12),
          decoration: InputDecoration(
            hintText: l10n.choose_a_runner_to_see_the_command,
            border: const OutlineInputBorder(),
            suffixIcon: IconButton(
              tooltip: l10n.copy_command,
              onPressed: hasCommand ? onCopyLaunchCommand : null,
              icon: const Icon(Icons.copy),
            ),
          ),
        );
      },
    );
  }
}
