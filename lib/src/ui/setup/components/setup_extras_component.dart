import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

import 'setup_section_widget.dart';
import 'setup_switch_card.dart';

class SetupExtrasComponent extends StatelessWidget {
  const SetupExtrasComponent({
    super.key,
    required this.usesMangoHud,
    required this.usesGameMode,
    required this.onUsesMangoHudChanged,
    required this.onUsesGameModeChanged,
  });

  final bool usesMangoHud;
  final bool usesGameMode;
  final ValueChanged<bool> onUsesMangoHudChanged;
  final ValueChanged<bool> onUsesGameModeChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return SetupSectionWidget(
      title: l10n.extras,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: SetupSwitchCard(
              value: usesMangoHud,
              onChanged: onUsesMangoHudChanged,
              icon: Icons.speed_outlined,
              title: l10n.mangohud,
              description: l10n.shows_fps_and_temperatures_over_the_game,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: SetupSwitchCard(
              value: usesGameMode,
              onChanged: onUsesGameModeChanged,
              icon: Icons.bolt_outlined,
              title: l10n.gamemode,
              description: l10n.asks_the_system_for_full_performance,
            ),
          ),
        ],
      ),
    );
  }
}
