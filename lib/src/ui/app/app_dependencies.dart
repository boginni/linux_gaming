import 'package:feature_android_emulator/feature_android_emulator.dart';
import 'package:feature_custom_file_picker/feature_custom_file_picker.dart';
import 'package:feature_file_picker/feature_file_picker.dart';
import 'package:app_assets/app_assets.dart';
import 'package:feature_settings/feature_settings.dart';
import 'package:get_it/get_it.dart';
import 'package:platform_io/platform_io.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../domain/environment_settings.dart';
import '../../domain/repositories/android_environment_repository.dart';
import '../../domain/repositories/desktop_repository.dart';
import '../../domain/repositories/game_file_repository.dart';
import '../../domain/repositories/game_icon_repository.dart';
import '../../domain/repositories/game_launch_repository.dart';
import '../../domain/repositories/library_repository.dart';
import '../../domain/repositories/login_start_repository.dart';
import '../../domain/repositories/runner_repository.dart';
import '../../domain/repositories/tray_repository.dart';
import '../../domain/settings/linux_gaming_settings.dart';
import '../../external/datasources/android_emulator_datasource.dart';
import '../../external/datasources/android_sdk_datasource.dart';
import '../../external/datasources/apk_info_datasource.dart';
import '../../external/datasources/app_folders_datasource.dart';
import '../../external/datasources/clipboard_datasource.dart';
import '../../external/datasources/emulator_launch_options_datasource.dart';
import '../../external/datasources/file_manager_datasource.dart';
import '../../external/datasources/game_file_datasource.dart';
import '../../external/datasources/game_folder_datasource.dart';
import '../../external/datasources/game_icon_datasource.dart';
import '../../external/datasources/game_launch_datasource.dart';
import '../../external/datasources/launcher_tools_datasource.dart';
import '../../external/datasources/library_datasource.dart';
import '../../external/datasources/linux_distribution_datasource.dart';
import '../../external/datasources/login_start_datasource.dart';
import '../../external/datasources/runner_copy_datasource.dart';
import '../../external/datasources/runner_folders_datasource.dart';
import '../../external/datasources/saved_android_environments_datasource.dart';
import '../../external/datasources/saved_runners_datasource.dart';
import '../../external/datasources/tray_datasource.dart';
import '../../external/datasources/waydroid_datasource.dart';
import '../../external/repositories/android_environment_repository_impl.dart';
import '../../external/repositories/desktop_repository_impl.dart';
import '../../external/repositories/game_file_repository_impl.dart';
import '../../external/repositories/game_icon_repository_impl.dart';
import '../../external/repositories/game_launch_repository_impl.dart';
import '../../external/repositories/library_repository_impl.dart';
import '../../external/repositories/login_start_repository_impl.dart';
import '../../external/repositories/runner_repository_impl.dart';
import '../../external/repositories/tray_repository_impl.dart';
import '../../external/stores/running_games_store.dart';
import '../../external/stores/tray_store.dart';
import 'app_routes.dart';
import 'extensions/file_picker_texts_extension.dart';
import 'plugins/game_file_icon_reader.dart';
import 'plugins/game_file_icon_store.dart';

class AppDependencies {
  static final GetIt _app = GetIt.asNewInstance();

  static void init() {
    _registerAll(_app);
  }

  static void _registerAll(GetIt locator) {
    locator.registerSingleton(const EnvironmentSettings());

    locator.registerLazySingleton(HostPlatformDatasource.forThisPlatform);
    locator.registerLazySingleton(FileSystemDatasource.forThisPlatform);
    locator.registerLazySingleton(ProcessDatasource.forThisPlatform);
    locator.registerLazySingleton(BackgroundWorkDatasource.forThisPlatform);
    locator.registerLazySingleton(RunningGamesStore.new);
    locator.registerLazySingleton(EmulatorScreensStore.new);
    locator.registerLazySingleton(SharedPreferencesAsync.new);
    locator.registerLazySingleton(AppRoutes.new);

    locator.registerLazySingleton<FilePicker>(() {
      final isDesktop = locator
          .get<HostPlatformDatasource>()
          .platform
          .isDesktop;

      if (isDesktop) {
        return CustomFilePicker(
          navigatorKey: locator.get<AppRoutes>().navigatorKey,
          plugins: [
            GameFileIconReader(
              locator.get(),
              locator.get(),
              store: GameFileIconStore(),
            ),
          ],
          texts: (context) {
            return context.filePickerTexts;
          },
        );
      }

      return const FileSelectorFilePicker();
    });

    locator.registerFactory(
      () => GameFileDatasource(locator.get(), locator.get()),
    );

    locator.registerFactory(
      () => AppFoldersDatasource(locator.get(), locator.get()),
    );

    locator.registerFactory(
      () => GameIconDatasource(locator.get(), locator.get(), locator.get()),
    );

    locator.registerFactory(
      () => GameFolderDatasource(locator.get(), locator.get()),
    );

    locator.registerFactory(
      () => ApkInfoDatasource(locator.get(), locator.get()),
    );

    locator.registerFactory<GameIconRepository>(
      () => GameIconRepositoryImpl(locator.get()),
    );

    locator.registerFactory<GameFileRepository>(
      () => GameFileRepositoryImpl(
        locator.get(),
        locator.get(),
        locator.get(),
        locator.get(),
        locator.get(),
      ),
    );

    locator.registerFactory(
      () => LibraryDatasource(locator.get(), locator.get()),
    );

    locator.registerFactory<LibraryRepository>(
      () => LibraryRepositoryImpl(locator.get(), locator.get(), locator.get()),
    );

    locator.registerFactory(
      () => FileManagerDatasource(locator.get(), locator.get()),
    );

    locator.registerFactory(() => const ClipboardDatasource());

    locator.registerFactory<DesktopRepository>(
      () => DesktopRepositoryImpl(locator.get(), locator.get(), locator.get()),
    );

    locator.registerFactory(() => LinuxDistributionDatasource(locator.get()));

    locator.registerFactory(
      () => GameLaunchDatasource(locator.get(), locator.get(), locator.get()),
    );

    locator.registerFactory(
      () => AndroidSdkDatasource(locator.get(), locator.get()),
    );

    locator.registerFactory(
      () => AndroidEmulatorDatasource(locator.get(), locator.get()),
    );

    locator.registerFactory(() => WaydroidDatasource(locator.get()));

    locator.registerFactory(
      () => SavedAndroidEnvironmentsDatasource(locator.get()),
    );
    locator.registerFactory(
      () => EmulatorLaunchOptionsDatasource(locator.get()),
    );

    locator.registerFactory<AndroidEnvironmentRepository>(
      () => AndroidEnvironmentRepositoryImpl(
        locator.get(),
        locator.get(),
        locator.get(),
        locator.get(),
        locator.get(),
        locator.get(),
        locator.get(),
      ),
    );

    locator.registerFactory(
      () => EmulatorConnectionDatasource(locator.get(), locator.get()),
    );
    locator.registerFactory(() => EmulatorControlDatasource(locator.get()));
    locator.registerFactory<EmulatorScreenRepository>(
      () => EmulatorScreenRepositoryImpl(
        locator.get(),
        locator.get(),
        locator.get(),
      ),
    );

    locator.registerFactory<GameLaunchRepository>(
      () => GameLaunchRepositoryImpl(
        locator.get(),
        locator.get(),
        locator.get(),
        locator.get(),
        locator.get(),
        store: locator.get(),
      ),
    );

    locator.registerFactory(
      () => RunnerFoldersDatasource(locator.get(), locator.get()),
    );

    locator.registerFactory(
      () => LauncherToolsDatasource(locator.get(), locator.get()),
    );

    locator.registerFactory(() => SavedRunnersDatasource(locator.get()));

    locator.registerFactory(
      () => RunnerCopyDatasource(locator.get(), locator.get(), locator.get()),
    );

    locator.registerFactory<RunnerRepository>(
      () => RunnerRepositoryImpl(
        locator.get(),
        locator.get(),
        locator.get(),
        locator.get(),
        locator.get(),
      ),
    );

    locator.registerLazySingleton<TrayRepository>(
      () => TrayRepositoryImpl(
        TrayDatasource.forThisPlatform(),
        locator.get(),
        store: TrayStore(),
        iconAsset: AppAssetsImages.trayIconPng,
      ),
    );

    locator.registerFactory(
      () => LoginStartDatasource(locator.get(), locator.get()),
    );

    locator.registerFactory<LoginStartRepository>(
      () => LoginStartRepositoryImpl(locator.get(), locator.get()),
    );

    locator.registerFactory<SettingsDatasource>(() {
      final preferences = locator.get<SharedPreferencesAsync>();

      return JsonTextSettingsDatasource(
        readText: () => preferences.getString('settings'),
        writeText: (text) => preferences.setString('settings', text),
      );
    });

    locator.registerLazySingleton(
      () => Settings(
        locator.get(),
        plugins: const [AppearanceSettings(), LinuxGamingSettings()],
      ),
    );
  }

  static void restart() {
    _app.reset();
  }

  static T get<T extends Object>() => _app.get();

  static void registerSingleton<T extends Object>(T instance) {
    _app.registerSingleton(instance);
  }
}
