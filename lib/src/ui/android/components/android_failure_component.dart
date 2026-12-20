import 'package:app_l10n/app_l10n.dart';
import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:flutter/material.dart';

class AndroidFailureComponent extends StatelessWidget {
  const AndroidFailureComponent({
    super.key,
    required this.failure,
  });

  final Failure failure;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final message = switch (failure) {
      UnsupportedPlatformFailure() => l10n.running_games_needs_linux,
      _ => l10n.could_not_look_for_android_environments,
    };

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Text(message, textAlign: TextAlign.center),
      ),
    );
  }
}
