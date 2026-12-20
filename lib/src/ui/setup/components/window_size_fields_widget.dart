import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'window_size_preset_widget.dart';

class WindowSizeFieldsWidget extends StatelessWidget {
  const WindowSizeFieldsWidget({
    super.key,
    required this.isEnabled,
    required this.windowWidth,
    required this.windowHeight,
    required this.onWindowSizeChosen,
  });

  final bool isEnabled;
  final TextEditingController windowWidth;
  final TextEditingController windowHeight;
  final void Function({required int width, required int height})
  onWindowSizeChosen;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Row(
        children: [
          SizedBox(
            width: 96,
            child: TextField(
              controller: windowWidth,
              enabled: isEnabled,
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              decoration: InputDecoration(
                labelText: l10n.width,
                isDense: true,
              ),
            ),
          ),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 8),
            child: Text('×'),
          ),
          SizedBox(
            width: 96,
            child: TextField(
              controller: windowHeight,
              enabled: isEnabled,
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              decoration: InputDecoration(
                labelText: l10n.height,
                isDense: true,
              ),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                WindowSizePresetWidget(
                  width: 1280,
                  height: 720,
                  onChosen: isEnabled ? onWindowSizeChosen : null,
                ),
                WindowSizePresetWidget(
                  width: 1920,
                  height: 1080,
                  onChosen: isEnabled ? onWindowSizeChosen : null,
                ),
                WindowSizePresetWidget(
                  width: 2560,
                  height: 1440,
                  onChosen: isEnabled ? onWindowSizeChosen : null,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
