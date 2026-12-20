import 'package:custom_go_router/custom_go_router.dart';
import 'package:feature_android_emulator_components/feature_android_emulator_components.dart';
import 'package:flutter/material.dart';

import '../app/app_dependencies.dart';
import 'pages/emulator_screen_page.dart';

class EmulatorScreenRouteConfig extends AppRouteConfig {
  static const basePath = 'emulator-screen';

  @override
  final fullPath = '/$basePath';

  @override
  bool hasValidParams(Map<String, String> params, {Object? extra}) {
    return params['device']?.isNotEmpty ?? false;
  }

  @override
  AppRoute getRouteFromParams(Map<String, String> params) {
    return EmulatorScreenRoute(deviceName: params['device']);
  }
}

class EmulatorScreenRoute extends AppRoute {
  EmulatorScreenRoute({required this.deviceName});

  final String? deviceName;

  late final store = EmulatorScreenStore();

  @override
  String toPath() => Uri(
    path: '/${EmulatorScreenRouteConfig.basePath}',
    queryParameters: {'device': ?deviceName},
  ).toString();

  @override
  Widget toScreen({Object? extra}) {
    return EmulatorScreenPage(
      controller: EmulatorScreenController(
        AppDependencies.get(),
        store: store,
        deviceName: deviceName,
        fingersController: EmulatorFingersController(
          AppDependencies.get(),
          store: store,
          deviceName: deviceName,
        ),
      ),
    );
  }
}
