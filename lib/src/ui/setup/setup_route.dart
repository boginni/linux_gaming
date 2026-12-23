import 'package:custom_go_router/custom_go_router.dart';
import 'package:flutter/material.dart';

import '../app/app_dependencies.dart';
import 'controllers/setup_controller.dart';
import 'controllers/setup_games_folder_controller.dart';
import 'controllers/setup_icon_controller.dart';
import 'controllers/setup_launch_command_controller.dart';
import 'controllers/setup_launch_options_controller.dart';
import 'controllers/setup_store.dart';
import 'pages/setup_page.dart';

class SetupRouteConfig extends AppRouteConfig {
  static const basePath = 'setup';

  @override
  final fullPath = '/$basePath';

  @override
  bool hasValidParams(Map<String, String> params, {Object? extra}) {
    return params['path']?.isNotEmpty ?? false;
  }

  @override
  AppRoute getRouteFromParams(Map<String, String> params) {
    return SetupRoute(path: params['path']);
  }
}

class SetupRoute extends AppRoute {
  SetupRoute({required this.path});

  final String? path;

  late final store = SetupStore();
  late final launchOptionsController = SetupLaunchOptionsController(
    store: store,
  );

  @override
  String toPath() => Uri(
    path: '/${SetupRouteConfig.basePath}',
    queryParameters: {'path': ?path},
  ).toString();

  @override
  Widget toScreen({Object? extra}) {
    return SetupPage(
      controller: SetupController(
        AppDependencies.get(),
        AppDependencies.get(),
        AppDependencies.get(),
        AppDependencies.get(),
        AppDependencies.get(),
        AppDependencies.get(),
        store: store,
        launchOptionsController: launchOptionsController,
        iconController: SetupIconController(
          AppDependencies.get(),
          store: store,
        ),
        gamesFolderController: SetupGamesFolderController(
          AppDependencies.get(),
          AppDependencies.get(),
          store: store,
        ),
        launchCommandController: SetupLaunchCommandController(
          AppDependencies.get(),
          AppDependencies.get(),
          store: store,
          launchOptionsController: launchOptionsController,
        ),
        path: path,
      ),
    );
  }
}
