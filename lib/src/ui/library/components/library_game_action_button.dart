import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

class LibraryGameActionButton extends StatelessWidget {
  const LibraryGameActionButton({
    super.key,
    required this.isRunning,
    required this.onPlay,
  });

  final bool isRunning;
  final VoidCallback onPlay;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    if (isRunning) {
      return FilledButton.tonalIcon(
        onPressed: null,
        icon: const SizedBox.square(
          dimension: 16,
          child: CircularProgressIndicator(strokeWidth: 2),
        ),
        label: Text(l10n.running),
      );
    }

    return FilledButton.icon(
      onPressed: onPlay,
      icon: const Icon(Icons.play_arrow_rounded),
      label: Text(l10n.play),
    );
  }
}
