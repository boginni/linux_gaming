import 'package:app_l10n/app_l10n.dart';
import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:flutter/material.dart';

import 'runners_message_widget.dart';

class RunnersFailureComponent extends StatelessWidget {
  const RunnersFailureComponent({
    super.key,
    required this.failure,
  });

  final Failure failure;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final failureTitle = switch (failure) {
      UnsupportedPlatformFailure() => l10n.running_games_needs_linux,
      _ => l10n.could_not_find_the_runners,
    };

    return RunnersMessageWidget(
      icon: Icons.error_outline,
      title: failureTitle,
    );
  }
}
