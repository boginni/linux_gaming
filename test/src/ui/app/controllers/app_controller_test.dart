import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:feature_settings/feature_settings.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:linux_gaming/src/domain/dto/entities/runners/found_runners_entity.dart';
import 'package:linux_gaming/src/domain/repositories/login_start_repository.dart';
import 'package:linux_gaming/src/domain/repositories/runner_repository.dart';
import 'package:linux_gaming/src/domain/repositories/tray_repository.dart';
import 'package:linux_gaming/src/domain/settings/linux_gaming_settings.dart';
import 'package:linux_gaming/src/ui/app/app_routes.dart';
import 'package:linux_gaming/src/ui/app/controllers/app_controller.dart';
import 'package:mocktail/mocktail.dart';

class MockSettings extends Mock implements Settings {}

class MockTrayRepository extends Mock implements TrayRepository {}

class MockLoginStartRepository extends Mock implements LoginStartRepository {}

class MockRunnerRepository extends Mock implements RunnerRepository {}

void main() {
  late MockSettings settings;
  late MockRunnerRepository runnerRepository;
  late AppController controller;

  setUp(() {
    settings = MockSettings();
    runnerRepository = MockRunnerRepository();
    controller = AppController(
      settings,
      MockTrayRepository(),
      MockLoginStartRepository(),
      runnerRepository,
      appRoutes: AppRoutes(),
      startsInBackground: false,
    );
    when(() => runnerRepository.findRunners()).thenAnswer(
      (invocation) async =>
          const Result.success(FoundRunnersEntity(runners: [])),
    );
  });

  test(
    'given finding runners at startup is on when asked then runners are searched',
    () async {
      when(
        () => settings.get(LinuxGamingSettings.findsRunnersAtStartup),
      ).thenReturn(true);

      await controller.findRunnersIfAsked();

      verify(() => runnerRepository.findRunners()).called(1);
    },
  );

  test(
    'given finding runners at startup is off when asked then nothing is searched',
    () async {
      when(
        () => settings.get(LinuxGamingSettings.findsRunnersAtStartup),
      ).thenReturn(false);

      await controller.findRunnersIfAsked();

      verifyNever(() => runnerRepository.findRunners());
    },
  );
}
