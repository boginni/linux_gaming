import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

class AndroidEnvironmentMenuButtonWidget extends StatelessWidget {
  const AndroidEnvironmentMenuButtonWidget({
    super.key,
    required this.label,
    required this.isRunning,
    required this.onPressed,
  });

  final String label;
  final bool isRunning;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return OutlinedButton(
      onPressed: onPressed,
      style: OutlinedButton.styleFrom(
        padding: const EdgeInsets.all(16),
        alignment: Alignment.centerLeft,
      ),
      child: Row(
        children: [
          const Icon(Icons.android),
          const SizedBox(width: 12),
          Expanded(child: Text(label)),
          if (isRunning)
            Chip(
              avatar: Icon(
                Icons.circle,
                size: 12,
                color: Colors.green.shade400,
              ),
              label: Text(context.l10n.running),
            ),
          const Icon(Icons.arrow_drop_down),
        ],
      ),
    );
  }
}
