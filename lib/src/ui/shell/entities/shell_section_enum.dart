import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

enum ShellSectionEnum {
  library,
  runners,
  android,
  settings;

  IconData get icon => switch (this) {
    ShellSectionEnum.library => Icons.sports_esports_outlined,
    ShellSectionEnum.runners => Icons.wine_bar_outlined,
    ShellSectionEnum.android => Icons.android_outlined,
    ShellSectionEnum.settings => Icons.settings_outlined,
  };

  IconData get selectedIcon => switch (this) {
    ShellSectionEnum.library => Icons.sports_esports,
    ShellSectionEnum.runners => Icons.wine_bar,
    ShellSectionEnum.android => Icons.android,
    ShellSectionEnum.settings => Icons.settings,
  };

  String label(AppLocalizations l10n) => switch (this) {
    ShellSectionEnum.library => l10n.library,
    ShellSectionEnum.runners => l10n.runners,
    ShellSectionEnum.android => l10n.android,
    ShellSectionEnum.settings => l10n.settings,
  };
}
