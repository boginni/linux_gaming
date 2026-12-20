import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/widgets.dart';

import '../../../domain/dto/entities/app/tray_menu_entity.dart';

extension TrayMenuExtension on BuildContext {
  TrayMenuEntity get trayMenu => TrayMenuEntity(
    tooltip: l10n.app_title,
    open: l10n.open,
    quit: l10n.quit,
  );
}
