import 'package:feature_file_picker/feature_file_picker.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:linux_gaming/src/domain/repositories/android_environment_repository.dart';
import 'package:linux_gaming/src/domain/repositories/game_file_repository.dart';
import 'package:linux_gaming/src/domain/repositories/game_icon_repository.dart';
import 'package:linux_gaming/src/domain/repositories/game_launch_repository.dart';
import 'package:linux_gaming/src/domain/repositories/library_repository.dart';
import 'package:linux_gaming/src/domain/repositories/login_start_repository.dart';
import 'package:linux_gaming/src/domain/repositories/runner_repository.dart';
import 'package:linux_gaming/src/ui/app/app_dependencies.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

void main() {
  setUp(() {
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty();
    AppDependencies.init();
  });

  tearDown(AppDependencies.restart);

  test(
    'given the app starts when every dependency is built then none needs itself',
    () {
      expect(AppDependencies.get<FilePicker>(), isNotNull);
      expect(AppDependencies.get<GameFileRepository>(), isNotNull);
      expect(AppDependencies.get<GameIconRepository>(), isNotNull);
      expect(AppDependencies.get<LibraryRepository>(), isNotNull);
      expect(AppDependencies.get<GameLaunchRepository>(), isNotNull);
      expect(AppDependencies.get<RunnerRepository>(), isNotNull);
      expect(AppDependencies.get<AndroidEnvironmentRepository>(), isNotNull);
      expect(AppDependencies.get<LoginStartRepository>(), isNotNull);
    },
  );
}
