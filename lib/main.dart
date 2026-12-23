import 'package:feature_settings/feature_settings.dart';
import 'package:flutter/material.dart';

import 'src/ui/app/app_dependencies.dart';
import 'src/ui/app/app_widget.dart';
import 'src/ui/app/controllers/app_controller.dart';

Future<void> main(List<String> arguments) async {
  WidgetsFlutterBinding.ensureInitialized();

  AppDependencies.init();

  final settings = AppDependencies.get<Settings>();
  final loadResult = await settings.load();

  settings.failures.listen((failure) => failure.throwError());

  final controller = AppController(
    settings,
    AppDependencies.get(),
    AppDependencies.get(),
    AppDependencies.get(),
    appRoutes: AppDependencies.get(),
    startsInBackground: arguments.contains('--background'),
  );

  AppDependencies.registerSingleton(controller);

  runApp(AppWidget(controller: controller));

  if (loadResult.isFailure) {
    loadResult.failure.throwError();
  }
}
