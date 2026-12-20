import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

import '../entities/shell_section_enum.dart';

class ShellNavigationRailComponent extends StatelessWidget {
  const ShellNavigationRailComponent({
    super.key,
    required this.selectedSection,
    required this.onSectionSelected,
  });

  final ShellSectionEnum selectedSection;
  final ValueChanged<ShellSectionEnum> onSectionSelected;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return NavigationRail(
      selectedIndex: selectedSection.index,
      labelType: NavigationRailLabelType.all,
      onDestinationSelected: (index) {
        onSectionSelected(ShellSectionEnum.values[index]);
      },
      destinations: [
        for (final section in ShellSectionEnum.values)
          NavigationRailDestination(
            icon: Icon(section.icon),
            selectedIcon: Icon(section.selectedIcon),
            label: Text(section.label(l10n)),
          ),
      ],
    );
  }
}
