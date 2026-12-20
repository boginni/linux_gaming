import 'package:flutter/material.dart';

class SetupSwitchCard extends StatelessWidget {
  const SetupSwitchCard({
    super.key,
    required this.value,
    required this.onChanged,
    required this.icon,
    required this.title,
    required this.description,
  });

  final bool value;
  final ValueChanged<bool> onChanged;
  final IconData icon;
  final String title;
  final String description;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      child: SwitchListTile(
        value: value,
        onChanged: onChanged,
        secondary: Icon(icon),
        title: Text(title),
        subtitle: Text(description),
      ),
    );
  }
}
