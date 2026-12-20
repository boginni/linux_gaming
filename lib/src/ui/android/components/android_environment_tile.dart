import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

import '../../../domain/dto/entities/android/android_environment_entity.dart';
import 'android_environment_power_widget.dart';

class AndroidEnvironmentTile extends StatelessWidget {
  const AndroidEnvironmentTile({
    super.key,
    required this.environment,
    required this.countdownSeconds,
    required this.isStarting,
    required this.isStopping,
    required this.isRunning,
    required this.onStart,
    required this.onCancelStart,
    required this.onStop,
    required this.onForceStop,
    required this.onEditLaunchOptions,
    required this.onShowScreen,
  });

  final AndroidEnvironmentEntity environment;
  final int? countdownSeconds;
  final bool isStarting;
  final bool isStopping;
  final bool isRunning;
  final VoidCallback onStart;
  final VoidCallback onCancelStart;
  final VoidCallback onStop;
  final VoidCallback onForceStop;
  final VoidCallback? onEditLaunchOptions;
  final VoidCallback? onShowScreen;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final apiLevel = environment.apiLevel;

    return ListTile(
      leading: const Icon(Icons.phone_android),
      title: Text(environment.name),
      subtitle: Row(
        children: [
          Icon(
            Icons.circle,
            size: 10,
            color: isRunning ? Colors.green.shade400 : Colors.grey,
          ),
          const SizedBox(width: 6),
          Text(isRunning ? l10n.running : l10n.off),
          const Text(' · '),
          Text(
            apiLevel == null
                ? l10n.android_version_known_once_started
                : l10n.android_api_x('$apiLevel'),
          ),
        ],
      ),
      trailing: Wrap(
        spacing: 8,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          for (final abi in environment.abis) Chip(label: Text(abi)),
          if (environment.hasPlayStore) Chip(label: Text(l10n.play_store)),
          if (onShowScreen != null)
            IconButton(
              tooltip: l10n.show_its_screen_in_this_app,
              onPressed: onShowScreen,
              icon: const Icon(Icons.cast),
            ),
          if (onEditLaunchOptions != null)
            IconButton(
              tooltip: l10n.launch_options,
              onPressed: onEditLaunchOptions,
              icon: const Icon(Icons.tune),
            ),
          AndroidEnvironmentPowerWidget(
            countdownSeconds: countdownSeconds,
            isStarting: isStarting,
            isStopping: isStopping,
            isRunning: isRunning,
            onStart: onStart,
            onCancelStart: onCancelStart,
            onStop: onStop,
            onForceStop: onForceStop,
          ),
        ],
      ),
    );
  }
}
