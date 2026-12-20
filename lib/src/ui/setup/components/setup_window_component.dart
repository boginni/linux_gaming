import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

import '../../../domain/dto/entities/library/window_mode_enum.dart';
import 'setup_section_widget.dart';
import 'window_size_fields_widget.dart';

class SetupWindowComponent extends StatelessWidget {
  const SetupWindowComponent({
    super.key,
    required this.windowMode,
    required this.windowWidth,
    required this.windowHeight,
    required this.onWindowModeChanged,
    required this.onWindowSizeChosen,
  });

  final WindowModeEnum windowMode;
  final TextEditingController windowWidth;
  final TextEditingController windowHeight;
  final ValueChanged<WindowModeEnum> onWindowModeChanged;
  final void Function({required int width, required int height})
  onWindowSizeChosen;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final hasFixedSize = windowMode != WindowModeEnum.likeTheGameWants;
    final modeDescription = switch (windowMode) {
      WindowModeEnum.likeTheGameWants => l10n.the_game_picks_its_own_window,
      WindowModeEnum.wineVirtualDesktop =>
        l10n.the_game_runs_inside_a_window_of_this_size,
      WindowModeEnum.gamescope => l10n.gamescope_runs_the_game_at_this_size,
    };

    return SetupSectionWidget(
      title: l10n.window,
      child: Card(
        margin: EdgeInsets.zero,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SegmentedButton<WindowModeEnum>(
                segments: [
                  ButtonSegment(
                    value: WindowModeEnum.likeTheGameWants,
                    icon: const Icon(Icons.fit_screen_outlined),
                    label: Text(l10n.like_the_game_wants),
                  ),
                  ButtonSegment(
                    value: WindowModeEnum.wineVirtualDesktop,
                    icon: const Icon(Icons.crop_square_outlined),
                    label: Text(l10n.fixed_size_window),
                  ),
                  ButtonSegment(
                    value: WindowModeEnum.gamescope,
                    icon: const Icon(Icons.aspect_ratio_outlined),
                    label: Text(l10n.gamescope),
                  ),
                ],
                selected: {windowMode},
                onSelectionChanged: (selectedModes) {
                  onWindowModeChanged(selectedModes.first);
                },
              ),
              const SizedBox(height: 12),
              SizedBox(
                height: 36,
                child: Text(
                  modeDescription,
                  style: Theme.of(context).textTheme.bodySmall,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              WindowSizeFieldsWidget(
                isEnabled: hasFixedSize,
                windowWidth: windowWidth,
                windowHeight: windowHeight,
                onWindowSizeChosen: onWindowSizeChosen,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
