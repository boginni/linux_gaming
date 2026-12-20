import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

class EmulatorBootChoicesWidget extends StatelessWidget {
  const EmulatorBootChoicesWidget({
    super.key,
    required this.startsFromColdBoot,
    required this.savesStateOnExit,
    required this.showsBootAnimation,
    required this.playsAudio,
    required this.onStartsFromColdBootChanged,
    required this.onSavesStateOnExitChanged,
    required this.onShowsBootAnimationChanged,
    required this.onPlaysAudioChanged,
  });

  final bool startsFromColdBoot;
  final bool savesStateOnExit;
  final bool showsBootAnimation;
  final bool playsAudio;
  final ValueChanged<bool> onStartsFromColdBootChanged;
  final ValueChanged<bool> onSavesStateOnExitChanged;
  final ValueChanged<bool> onShowsBootAnimationChanged;
  final ValueChanged<bool> onPlaysAudioChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      childAspectRatio: 6,
      children: [
        CheckboxListTile(
          value: startsFromColdBoot,
          onChanged: (isChecked) =>
              onStartsFromColdBootChanged(isChecked ?? false),
          title: Text(l10n.cold_boot_every_time),
          dense: true,
        ),
        CheckboxListTile(
          value: savesStateOnExit,
          onChanged: (isChecked) =>
              onSavesStateOnExitChanged(isChecked ?? false),
          title: Text(l10n.save_state_when_closed),
          dense: true,
        ),
        CheckboxListTile(
          value: showsBootAnimation,
          onChanged: (isChecked) =>
              onShowsBootAnimationChanged(isChecked ?? false),
          title: Text(l10n.show_boot_animation),
          dense: true,
        ),
        CheckboxListTile(
          value: playsAudio,
          onChanged: (isChecked) => onPlaysAudioChanged(isChecked ?? false),
          title: Text(l10n.play_sound),
          dense: true,
        ),
      ],
    );
  }
}
