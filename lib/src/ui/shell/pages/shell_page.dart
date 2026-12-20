import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../components/shell_navigation_rail_component.dart';
import '../entities/shell_section_enum.dart';

class ShellPage extends StatelessWidget {
  const ShellPage({
    super.key,
    required this.navigationShell,
  });

  final StatefulNavigationShell navigationShell;

  void _openSection(ShellSectionEnum section) {
    final isSectionAlreadyOpen = section.index == navigationShell.currentIndex;

    navigationShell.goBranch(
      section.index,
      initialLocation: isSectionAlreadyOpen,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Row(
        children: [
          ShellNavigationRailComponent(
            selectedSection:
                ShellSectionEnum.values[navigationShell.currentIndex],
            onSectionSelected: _openSection,
          ),
          const VerticalDivider(width: 1),
          Expanded(child: navigationShell),
        ],
      ),
    );
  }
}
