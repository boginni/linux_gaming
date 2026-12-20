import 'package:flutter/material.dart';

class WindowSizePresetWidget extends StatelessWidget {
  const WindowSizePresetWidget({
    super.key,
    required this.width,
    required this.height,
    required this.onChosen,
  });

  final int width;
  final int height;
  final void Function({required int width, required int height})? onChosen;

  @override
  Widget build(BuildContext context) {
    final onChosen = this.onChosen;

    return ActionChip(
      label: Text('$width × $height'),
      onPressed: onChosen == null
          ? null
          : () => onChosen(width: width, height: height),
    );
  }
}
