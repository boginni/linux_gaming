import 'package:flutter/material.dart';

class AndroidKindGroupComponent extends StatelessWidget {
  const AndroidKindGroupComponent({
    super.key,
    required this.title,
    required this.description,
    required this.missingMessage,
    required this.children,
    this.setupCommands,
  });

  final String title;
  final String description;
  final String missingMessage;
  final List<Widget> children;
  final Widget? setupCommands;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 24, 16, 4),
          child: Text(title, style: textTheme.titleSmall),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
          child: Text(description, style: textTheme.bodySmall),
        ),
        Card(
          clipBehavior: Clip.antiAlias,
          child: Column(
            children: children.isEmpty
                ? [
                    ListTile(
                      leading: const Icon(Icons.info_outline),
                      title: Text(missingMessage),
                    ),
                    ?setupCommands,
                  ]
                : children,
          ),
        ),
      ],
    );
  }
}
