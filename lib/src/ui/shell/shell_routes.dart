import 'package:custom_go_router/custom_go_router.dart';
import 'package:go_router/go_router.dart';

import '../android/android_route.dart';
import '../library/library_route.dart';
import '../runners/runners_route.dart';
import '../settings/settings_route.dart';
import 'entities/shell_section_enum.dart';
import 'pages/shell_page.dart';

/// The side rail, built once with one branch per [ShellSectionEnum].
///
/// QUIRK: `custom_go_router` doesn't offer go_router's `StatefulShellRoute`
/// yet. Each branch keeps its page and store while another is shown.
class ShellRoutes {
  const ShellRoutes();

  StatefulShellRoute get route {
    return StatefulShellRoute.indexedStack(
      builder: (context, state, navigationShell) {
        return ShellPage(navigationShell: navigationShell);
      },
      branches: [
        for (final section in ShellSectionEnum.values)
          StatefulShellBranch(
            routes: [
              CustomGoRoute(
                config: switch (section) {
                  ShellSectionEnum.library => LibraryRouteConfig(),
                  ShellSectionEnum.runners => RunnersRouteConfig(),
                  ShellSectionEnum.android => AndroidRouteConfig(),
                  ShellSectionEnum.settings => SettingsRouteConfig(),
                },
              ),
            ],
          ),
      ],
    );
  }
}
