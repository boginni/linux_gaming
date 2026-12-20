import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

import '../../../domain/dto/entities/android/apk_info_entity.dart';

class ApkInfoComponent extends StatelessWidget {
  const ApkInfoComponent({
    super.key,
    required this.apkInfo,
  });

  final ApkInfoEntity apkInfo;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final versionName = apkInfo.versionName;
    final minSdk = apkInfo.minSdk;
    final abisLabel = apkInfo.abis.isEmpty
        ? l10n.runs_on_any_processor
        : apkInfo.abis.join(', ');

    return Card(
      margin: EdgeInsets.zero,
      child: Column(
        children: [
          ListTile(
            leading: const Icon(Icons.inventory_2_outlined),
            title: SelectableText(apkInfo.packageName),
          ),
          if (versionName != null)
            ListTile(
              leading: const Icon(Icons.tag),
              title: Text(l10n.version_x(versionName)),
            ),
          if (minSdk != null)
            ListTile(
              leading: const Icon(Icons.android),
              title: Text(l10n.needs_android_api_x('$minSdk')),
            ),
          ListTile(
            leading: const Icon(Icons.memory),
            title: Text(abisLabel),
          ),
          if (apkInfo.usesPlayServices)
            ListTile(
              leading: const Icon(Icons.shop_outlined),
              title: Text(l10n.uses_play_services),
            ),
        ],
      ),
    );
  }
}
