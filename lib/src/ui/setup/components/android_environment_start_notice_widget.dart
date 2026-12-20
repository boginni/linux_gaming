import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

import '../../../domain/dto/entities/android/android_environment_entity.dart';
import '../../../domain/dto/entities/android/android_environment_kind_enum.dart';

class AndroidEnvironmentStartNoticeWidget extends StatelessWidget {
  const AndroidEnvironmentStartNoticeWidget({
    super.key,
    required this.environment,
    required this.isRunning,
  });

  final AndroidEnvironmentEntity environment;
  final bool isRunning;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colorScheme = Theme.of(context).colorScheme;
    final isEmulator = environment.kind == AndroidEnvironmentKindEnum.emulator;
    final noticeIcon = isRunning
        ? Icons.check_circle_outline
        : Icons.power_settings_new;
    final noticeColor = isRunning ? Colors.green.shade400 : colorScheme.primary;
    final offNoticeText = isEmulator
        ? l10n.x_is_off_it_starts_first(environment.name)
        : l10n.waydroid_session_starts_first;
    final noticeText = isRunning
        ? l10n.x_is_already_running_the_app_opens_in_it(environment.name)
        : offNoticeText;

    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Row(
        children: [
          Icon(noticeIcon, color: noticeColor),
          const SizedBox(width: 12),
          Expanded(child: Text(noticeText)),
        ],
      ),
    );
  }
}
