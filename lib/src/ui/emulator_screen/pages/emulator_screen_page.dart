import 'package:app_l10n/app_l10n.dart';
import 'package:feature_android_emulator_components/feature_android_emulator_components.dart';
import 'package:flutter/material.dart';

class EmulatorScreenPage extends StatelessWidget {
  const EmulatorScreenPage({
    super.key,
    required this.controller,
  });

  final EmulatorScreenController controller;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final texts = EmulatorScreenTextsEntity(
      turnTheScreen: l10n.turn_the_screen,
      back: l10n.back,
      home: l10n.home,
      recentApps: l10n.recent_apps,
      noEmulatorWasGiven: l10n.no_emulator_was_given,
      thisEmulatorIsNotRunning: l10n.this_emulator_is_not_running,
      startItThenTryAgain: l10n.start_it_on_the_android_page_then_try_again,
      couldNotShowTheEmulatorScreen: l10n.could_not_show_the_emulator_screen,
      needsLinux: l10n.running_games_needs_linux,
      tryAgain: l10n.try_again,
      pressAKey: l10n.press_a_key,
      howToUseFingers: l10n.ctrl_click_holds_a_finger_shift_click_binds_a_key,
    );

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.emulator_screen),
        actions: [
          EmulatorScreenActionsView(controller: controller, texts: texts),
          const SizedBox(width: 8),
        ],
      ),
      body: EmulatorScreenView(controller: controller, texts: texts),
    );
  }
}
