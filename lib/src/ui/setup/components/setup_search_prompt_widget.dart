import 'package:flutter/material.dart';

class SetupSearchPromptWidget extends StatelessWidget {
  const SetupSearchPromptWidget({
    super.key,
    required this.message,
    required this.buttonLabel,
    required this.isSearching,
    required this.onSearch,
  });

  final String message;
  final String buttonLabel;
  final bool isSearching;
  final VoidCallback onSearch;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: EdgeInsets.zero,
      child: ListTile(
        leading: const Icon(Icons.search),
        title: Text(message),
        trailing: isSearching
            ? const SizedBox.square(
                dimension: 24,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            : FilledButton.tonal(
                onPressed: onSearch,
                child: Text(buttonLabel),
              ),
      ),
    );
  }
}
