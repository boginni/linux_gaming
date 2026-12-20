import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

class AndroidEmptyComponent extends StatelessWidget {
  const AndroidEmptyComponent({
    super.key,
    required this.onFindEnvironments,
  });

  final VoidCallback onFindEnvironments;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 520),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.android, size: 56, color: theme.colorScheme.outline),
              const SizedBox(height: 16),
              Text(
                l10n.find_where_android_apps_can_run,
                style: theme.textTheme.titleMedium,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                l10n.android_apps_run_in_the_emulator_or_waydroid,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),
              FilledButton.icon(
                onPressed: onFindEnvironments,
                icon: const Icon(Icons.search),
                label: Text(l10n.find_android_environments),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
