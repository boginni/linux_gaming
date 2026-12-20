import 'package:custom_go_router/custom_go_router.dart';
import 'package:flutter/material.dart';

import '../app/app_dependencies.dart';
import 'controllers/android_controller.dart';
import 'controllers/emulator_launch_options_controller.dart';
import 'controllers/android_store.dart';
import 'pages/android_page.dart';

class AndroidRouteConfig extends AppRouteConfig {
  static const basePath = 'android';

  @override
  final fullPath = '/$basePath';

  @override
  bool hasValidParams(Map<String, String> params, {Object? extra}) {
    return true;
  }

  @override
  AppRoute getRouteFromParams(Map<String, String> params) {
    return AndroidRoute();
  }
}

class AndroidRoute extends AppRoute {
  AndroidRoute();

  late final store = AndroidStore();

  @override
  String toPath() => Uri(
    path: '/${AndroidRouteConfig.basePath}',
  ).toString();

  @override
  Widget toScreen({Object? extra}) {
    return AndroidPage(
      controller: AndroidController(
        AppDependencies.get(),
        AppDependencies.get(),
        store: store,
        emulatorLaunchOptionsController: EmulatorLaunchOptionsController(
          AppDependencies.get(),
          store: store.emulatorLaunchOptions,
        ),
      ),
    );
  }
}
