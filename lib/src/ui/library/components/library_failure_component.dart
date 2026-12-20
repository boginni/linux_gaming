import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

class LibraryFailureComponent extends StatelessWidget {
  const LibraryFailureComponent({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.error_outline, size: 48, color: theme.colorScheme.error),
          const SizedBox(height: 16),
          Text(
            context.l10n.could_not_load_the_library,
            style: theme.textTheme.titleMedium,
          ),
        ],
      ),
    );
  }
}
