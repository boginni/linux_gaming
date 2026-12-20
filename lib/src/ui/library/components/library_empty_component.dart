import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

class LibraryEmptyComponent extends StatelessWidget {
  const LibraryEmptyComponent({
    super.key,
    required this.onChooseGameFile,
  });

  final VoidCallback onChooseGameFile;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(32),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 520),
          child: Card.outlined(
            child: Padding(
              padding: const EdgeInsets.all(40),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CircleAvatar(
                    radius: 44,
                    backgroundColor: colorScheme.primaryContainer,
                    child: Icon(
                      Icons.sports_esports_outlined,
                      size: 44,
                      color: colorScheme.onPrimaryContainer,
                    ),
                  ),
                  const SizedBox(height: 24),
                  Text(
                    l10n.your_library_is_empty,
                    style: theme.textTheme.headlineSmall,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    l10n.add_windows_game_or_android_app,
                    style: theme.textTheme.bodyLarge?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 32),
                  FilledButton.icon(
                    onPressed: onChooseGameFile,
                    icon: const Icon(Icons.folder_open),
                    label: Text(l10n.choose_exe_or_apk),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
