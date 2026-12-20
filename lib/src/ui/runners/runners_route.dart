import 'package:custom_go_router/custom_go_router.dart';
import 'package:flutter/material.dart';

import '../app/app_dependencies.dart';
import 'controllers/runners_controller.dart';
import 'controllers/runners_store.dart';
import 'pages/runners_page.dart';

class RunnersRouteConfig extends AppRouteConfig {
  static const basePath = 'runners';

  @override
  final fullPath = '/$basePath';

  @override
  bool hasValidParams(Map<String, String> params, {Object? extra}) {
    return true;
  }

  @override
  AppRoute getRouteFromParams(Map<String, String> params) {
    return RunnersRoute();
  }
}

class RunnersRoute extends AppRoute {
  RunnersRoute();

  late final store = RunnersStore();

  @override
  String toPath() => Uri(
    path: '/${RunnersRouteConfig.basePath}',
  ).toString();

  @override
  Widget toScreen({Object? extra}) {
    return RunnersPage(
      controller: RunnersController(
        AppDependencies.get(),
        AppDependencies.get(),
        store: store,
      ),
    );
  }
}
