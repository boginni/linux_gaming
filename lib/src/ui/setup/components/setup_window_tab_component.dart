import 'package:flutter/material.dart';

import '../../../domain/dto/entities/library/window_mode_enum.dart';
import 'setup_extras_component.dart';
import 'setup_window_component.dart';

class SetupWindowTabComponent extends StatelessWidget {
  const SetupWindowTabComponent({
    super.key,
    required this.windowMode,
    required this.windowWidth,
    required this.windowHeight,
    required this.usesMangoHud,
    required this.usesGameMode,
    required this.onWindowModeChanged,
    required this.onWindowSizeChosen,
    required this.onUsesMangoHudChanged,
    required this.onUsesGameModeChanged,
  });

  final WindowModeEnum windowMode;
  final TextEditingController windowWidth;
  final TextEditingController windowHeight;
  final bool usesMangoHud;
  final bool usesGameMode;
  final ValueChanged<WindowModeEnum> onWindowModeChanged;
  final void Function({required int width, required int height})
  onWindowSizeChosen;
  final ValueChanged<bool> onUsesMangoHudChanged;
  final ValueChanged<bool> onUsesGameModeChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SetupWindowComponent(
          windowMode: windowMode,
          windowWidth: windowWidth,
          windowHeight: windowHeight,
          onWindowModeChanged: onWindowModeChanged,
          onWindowSizeChosen: onWindowSizeChosen,
        ),
        SetupExtrasComponent(
          usesMangoHud: usesMangoHud,
          usesGameMode: usesGameMode,
          onUsesMangoHudChanged: onUsesMangoHudChanged,
          onUsesGameModeChanged: onUsesGameModeChanged,
        ),
      ],
    );
  }
}
