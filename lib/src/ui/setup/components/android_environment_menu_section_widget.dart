import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

import '../../../domain/dto/entities/android/android_environment_entity.dart';
import '../../../domain/dto/entities/android/android_environment_kind_enum.dart';
import '../../../domain/dto/entities/android/apk_info_entity.dart';

class AndroidEnvironmentMenuSectionWidget extends StatelessWidget {
  const AndroidEnvironmentMenuSectionWidget({
    super.key,
    required this.kind,
    required this.environments,
    required this.apkInfo,
    required this.selectedEnvironmentId,
    required this.runningEnvironmentIds,
    required this.onEnvironmentSelected,
  });

  final AndroidEnvironmentKindEnum kind;
  final List<AndroidEnvironmentEntity> environments;
  final ApkInfoEntity apkInfo;
  final String? selectedEnvironmentId;
  final Set<String> runningEnvironmentIds;
  final ValueChanged<String> onEnvironmentSelected;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final kindLabel = switch (kind) {
      AndroidEnvironmentKindEnum.emulator => l10n.android_emulator,
      AndroidEnvironmentKindEnum.waydroid => l10n.waydroid,
    };

    if (environments.isEmpty) {
      return const SizedBox.shrink();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
          child: Text(
            kindLabel.toUpperCase(),
            style: theme.textTheme.labelSmall?.copyWith(
              color: theme.colorScheme.primary,
              letterSpacing: 1.2,
            ),
          ),
        ),

        for (final environment in environments)
          MenuItemButton(
            onPressed: apkInfo.canRunOn(environment)
                ? () => onEnvironmentSelected(environment.id)
                : null,
            leadingIcon: Icon(
              environment.id == selectedEnvironmentId
                  ? Icons.check
                  : Icons.phone_android,
            ),
            trailingIcon: Text(
              apiLabelOf(environment, l10n),
              style: theme.textTheme.labelSmall,
            ),
            child: Text(environment.name),
          ),
      ],
    );
  }

  String apiLabelOf(
    AndroidEnvironmentEntity environment,
    AppLocalizations l10n,
  ) {
    final apiLevel = '${environment.apiLevel ?? '?'}';
    final isRunning = runningEnvironmentIds.contains(environment.id);

    if (apkInfo.canRunOn(environment) == false) {
      return l10n.needs_android_api_x('${apkInfo.minSdk}');
    }

    if (isRunning) {
      return l10n.running_android_api_x(apiLevel);
    }

    return l10n.android_api_x(apiLevel);
  }
}
