import 'package:flutter_test/flutter_test.dart';
import 'package:linux_gaming/src/domain/dto/entities/runners/found_runners_entity.dart';
import 'package:linux_gaming/src/domain/dto/entities/runners/runner_entity.dart';
import 'package:linux_gaming/src/domain/dto/entities/runners/runner_kind_enum.dart';
import 'package:linux_gaming/src/domain/dto/entities/runners/runner_location_enum.dart';
import 'package:linux_gaming/src/ui/runners/components/runners_success_component.dart';

import '../../../../material_app_testing.dart';

void main() {
  testWidgets(
    'given runners in Steam and the system when shown then each location has its heading',
    (tester) async {
      const foundRunners = FoundRunnersEntity(
        runners: [
          RunnerEntity(
            name: 'GE-Proton11-18',
            folder: '/steam/GE-Proton11-18',
            kind: RunnerKindEnum.proton,
            location: RunnerLocationEnum.steam,
            version: 'GE-Proton11-18',
          ),
          RunnerEntity(
            name: 'Wine',
            folder: '/usr',
            kind: RunnerKindEnum.wine,
            location: RunnerLocationEnum.system,
            version: '10.0',
          ),
        ],
        umuLauncherVersion: '1.4.4',
      );

      await tester.pumpWidget(
        MaterialAppTesting(
          builder: (context) {
            return RunnersSuccessComponent(
              foundRunners: foundRunners,
              busyRunnerFolders: const {},
              appRunnersFolder: '/data/linux_gaming/runners',
              onShowInFiles: (path) {},
              onCopyToAppFolder: (runner) {},
              onRemoveCopy: (runner) {},
            );
          },
        ),
      );

      expect(find.text('umu-launcher 1.4.4'), findsOneWidget);
      expect(find.text('From Steam'), findsOneWidget);
      expect(find.text('Installed on the system'), findsOneWidget);
      expect(find.text('In the app folder'), findsNothing);
      expect(find.text('Wine · 10.0'), findsOneWidget);
      expect(find.text('Copy into the app'), findsOneWidget);
      expect(find.text('/data/linux_gaming/runners'), findsOneWidget);
    },
  );

  testWidgets(
    'given umu-launcher is missing when shown then it warns that Proton needs it',
    (tester) async {
      await tester.pumpWidget(
        MaterialAppTesting(
          builder: (context) {
            return RunnersSuccessComponent(
              busyRunnerFolders: const {},
              appRunnersFolder: '/data/linux_gaming/runners',
              onShowInFiles: (path) {},
              onCopyToAppFolder: (runner) {},
              onRemoveCopy: (runner) {},
              foundRunners: const FoundRunnersEntity(
                runners: [
                  RunnerEntity(
                    name: 'Wine',
                    folder: '/usr',
                    kind: RunnerKindEnum.wine,
                    location: RunnerLocationEnum.system,
                  ),
                ],
              ),
            );
          },
        ),
      );

      expect(find.text('umu-launcher is not installed'), findsOneWidget);
      expect(find.text('Wine · Unknown version'), findsOneWidget);
    },
  );
}
