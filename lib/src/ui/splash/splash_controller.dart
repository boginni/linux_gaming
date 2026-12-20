import '../../domain/dto/entities/app/tray_menu_entity.dart';
import '../app/controllers/app_controller.dart';
import 'splash_store.dart';

class SplashController {
  final SplashStore store;
  final AppController appController;

  const SplashController(
    this.appController, {
    required this.store,
  });

  Future<void> init({required TrayMenuEntity trayMenu}) async {
    store.state = SplashStoreState.loading();
    await appController.init(trayMenu: trayMenu);
  }
}
