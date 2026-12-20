import 'package:app_l10n/app_l10n.dart';
import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:flutter/material.dart';

import '../../../domain/failures/game_file_not_found_failure.dart';
import '../../../domain/failures/invalid_route_params_failure.dart';
import '../../../domain/failures/unsupported_game_file_failure.dart';

class SetupFailureComponent extends StatelessWidget {
  const SetupFailureComponent({
    super.key,
    required this.failure,
  });

  final Failure failure;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final failureTitle = switch (failure) {
      InvalidRouteParamsFailure() => l10n.no_file_was_given,
      GameFileNotFoundFailure() => l10n.this_file_no_longer_exists,
      UnsupportedGameFileFailure() => l10n.only_exe_and_apk_can_be_set_up,
      _ => l10n.could_not_read_this_file,
    };

    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.error_outline, size: 48, color: theme.colorScheme.error),
          const SizedBox(height: 16),
          Text(failureTitle, style: theme.textTheme.titleMedium),
        ],
      ),
    );
  }
}
