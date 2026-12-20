import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

import '../../../domain/dto/entities/android/android_environment_warning_enum.dart';

class AndroidEnvironmentWarningsWidget extends StatelessWidget {
  const AndroidEnvironmentWarningsWidget({
    super.key,
    required this.warnings,
  });

  final List<AndroidEnvironmentWarningEnum> warnings;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final warningColor = Theme.of(context).colorScheme.tertiary;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final warning in warnings)
          Padding(
            padding: const EdgeInsets.only(top: 8, left: 4),
            child: Row(
              children: [
                Icon(Icons.info_outline, size: 18, color: warningColor),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(switch (warning) {
                    AndroidEnvironmentWarningEnum.needsArmTranslation =>
                      l10n.built_for_arm_may_run_slower,
                    AndroidEnvironmentWarningEnum.lacksPlayServices =>
                      l10n.uses_play_services_this_environment_lacks,
                  }),
                ),
              ],
            ),
          ),
      ],
    );
  }
}
