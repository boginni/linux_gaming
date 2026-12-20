import 'package:custom_go_router/custom_go_router.dart';
import 'package:flutter/material.dart';

import '../app/app_dependencies.dart';
import 'controllers/library_controller.dart';
import 'controllers/library_store.dart';
import 'pages/library_page.dart';

class LibraryRouteConfig extends AppRouteConfig {
  static const basePath = 'library';

  @override
  final fullPath = '/$basePath';

  @override
  bool hasValidParams(Map<String, String> params, {Object? extra}) {
    return true;
  }

  @override
  AppRoute getRouteFromParams(Map<String, String> params) {
    return LibraryRoute();
  }
}

class LibraryRoute extends AppRoute {
  LibraryRoute();

  late final store = LibraryStore();

  @override
  String toPath() => Uri(
    path: '/${LibraryRouteConfig.basePath}',
  ).toString();

  @override
  Widget toScreen({Object? extra}) {
    return LibraryPage(
      controller: LibraryController(
        AppDependencies.get(),
        AppDependencies.get(),
        AppDependencies.get(),
        AppDependencies.get(),
        store: store,
      ),
    );
  }
}
