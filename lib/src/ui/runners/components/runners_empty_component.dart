import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

import 'runners_message_widget.dart';

class RunnersEmptyComponent extends StatelessWidget {
  const RunnersEmptyComponent({
    super.key,
    required this.hasSearched,
    required this.onFindRunners,
  });

  final bool hasSearched;
  final VoidCallback onFindRunners;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return RunnersMessageWidget(
      icon: hasSearched ? Icons.search_off : Icons.travel_explore,
      title: hasSearched
          ? l10n.no_proton_or_wine_found
          : l10n.find_proton_and_wine_on_this_computer,
      message: hasSearched
          ? l10n.install_proton_or_wine_then_search_again
          : l10n.runners_are_searched_only_when_you_ask,
      action: FilledButton.icon(
        onPressed: onFindRunners,
        icon: const Icon(Icons.search),
        label: Text(l10n.find_runners),
      ),
    );
  }
}
