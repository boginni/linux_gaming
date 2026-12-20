import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

import '../controllers/setup_tab_enum.dart';

class SetupTabsWidget extends StatefulWidget {
  const SetupTabsWidget({
    super.key,
    required this.tabs,
    required this.selectedTab,
    required this.onTabSelected,
  });

  final List<SetupTabEnum> tabs;
  final SetupTabEnum selectedTab;
  final ValueChanged<SetupTabEnum> onTabSelected;

  @override
  State<SetupTabsWidget> createState() => _SetupTabsWidgetState();
}

class _SetupTabsWidgetState extends State<SetupTabsWidget>
    with SingleTickerProviderStateMixin {
  late final tabController = TabController(
    length: widget.tabs.length,
    initialIndex: widget.tabs.indexOf(widget.selectedTab),
    vsync: this,
  );

  @override
  void didUpdateWidget(covariant SetupTabsWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    tabController.animateTo(widget.tabs.indexOf(widget.selectedTab));
  }

  @override
  void dispose() {
    tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return TabBar(
      controller: tabController,
      isScrollable: true,
      tabAlignment: TabAlignment.start,
      onTap: (tabIndex) => widget.onTabSelected(widget.tabs[tabIndex]),
      tabs: [
        for (final tab in widget.tabs)
          Tab(
            text: switch (tab) {
              SetupTabEnum.general => l10n.general,
              SetupTabEnum.windowAndPerformance => l10n.window_and_performance,
              SetupTabEnum.advanced => l10n.advanced,
              SetupTabEnum.appDetails => l10n.app_details,
            },
          ),
      ],
    );
  }
}
