import 'dart:typed_data';

import 'package:flutter/material.dart';

class GameFileIconWidget extends StatelessWidget {
  const GameFileIconWidget({
    super.key,
    required this.icon,
    required this.isAndroidApp,
    required this.isInLibrary,
    this.size = 24,
  });

  final Uint8List? icon;
  final bool isAndroidApp;
  final bool isInLibrary;
  final double size;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final icon = this.icon;
    final kindIcon = Icon(
      isAndroidApp ? Icons.android : Icons.desktop_windows_outlined,
      size: size,
      color: colorScheme.onSurfaceVariant,
    );

    return SizedBox.square(
      dimension: size,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned.fill(
            child: icon == null
                ? kindIcon
                : Image.memory(
                    icon,
                    filterQuality: FilterQuality.medium,
                    errorBuilder: (context, error, stackTrace) {
                      return kindIcon;
                    },
                  ),
          ),
          if (isInLibrary)
            Positioned(
              right: -4,
              bottom: -4,
              child: Container(
                decoration: BoxDecoration(
                  color: colorScheme.primary,
                  shape: BoxShape.circle,
                  border: Border.all(color: colorScheme.surface, width: 1.5),
                ),
                padding: const EdgeInsets.all(1),
                child: Icon(
                  Icons.sports_esports,
                  size: size * 0.4,
                  color: colorScheme.onPrimary,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
