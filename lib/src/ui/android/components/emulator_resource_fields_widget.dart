import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class EmulatorResourceFieldsWidget extends StatelessWidget {
  const EmulatorResourceFieldsWidget({
    super.key,
    required this.memoryMegabytes,
    required this.cpuCores,
  });

  final TextEditingController memoryMegabytes;
  final TextEditingController cpuCores;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return Row(
      children: [
        Expanded(
          child: TextField(
            controller: memoryMegabytes,
            keyboardType: TextInputType.number,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            decoration: InputDecoration(
              labelText: l10n.memory_in_mb,
              hintText: l10n.device_default,
              isDense: true,
            ),
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: TextField(
            controller: cpuCores,
            keyboardType: TextInputType.number,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            decoration: InputDecoration(
              labelText: l10n.cpu_cores,
              hintText: l10n.device_default,
              isDense: true,
            ),
          ),
        ),
      ],
    );
  }
}
