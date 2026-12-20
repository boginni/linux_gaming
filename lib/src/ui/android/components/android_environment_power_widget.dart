import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

class AndroidEnvironmentPowerWidget extends StatelessWidget {
  const AndroidEnvironmentPowerWidget({
    super.key,
    required this.countdownSeconds,
    required this.isStarting,
    required this.isStopping,
    required this.isRunning,
    required this.onStart,
    required this.onCancelStart,
    required this.onStop,
    required this.onForceStop,
  });

  final int? countdownSeconds;
  final bool isStarting;
  final bool isStopping;
  final bool isRunning;
  final VoidCallback onStart;
  final VoidCallback onCancelStart;
  final VoidCallback onStop;
  final VoidCallback onForceStop;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colorScheme = Theme.of(context).colorScheme;
    final countdownSeconds = this.countdownSeconds;
    final canStart = isRunning == false && isStarting == false;
    const spinner = SizedBox.square(
      dimension: 16,
      child: CircularProgressIndicator(strokeWidth: 2),
    );

    final startButton = switch (countdownSeconds) {
      final int secondsLeft => OutlinedButton.icon(
        onPressed: onCancelStart,
        icon: const Icon(Icons.close),
        label: Text(l10n.starting_in_x_cancel('$secondsLeft')),
      ),
      null when isStarting => FilledButton.tonalIcon(
        onPressed: null,
        icon: spinner,
        label: Text(l10n.starting),
      ),
      null => FilledButton.tonalIcon(
        onPressed: canStart ? onStart : null,
        icon: const Icon(Icons.play_arrow_rounded),
        label: Text(l10n.start),
      ),
    };

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(width: 230, child: startButton),
        const SizedBox(width: 8),
        SizedBox(
          width: 130,
          child: OutlinedButton.icon(
            onPressed: isStopping ? null : onStop,
            icon: isStopping ? spinner : const Icon(Icons.stop_rounded),
            label: Text(isStopping ? l10n.stopping : l10n.stop),
          ),
        ),
        IconButton(
          tooltip: l10n.force_stop,
          onPressed: onForceStop,
          color: colorScheme.error,
          icon: const Icon(Icons.power_settings_new),
        ),
      ],
    );
  }
}
