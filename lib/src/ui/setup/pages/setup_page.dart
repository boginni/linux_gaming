import 'package:app_l10n/app_l10n.dart';
import 'package:custom_go_router/custom_go_router.dart';
import 'package:flutter/material.dart';

import '../../library/library_route.dart';
import '../components/setup_failure_component.dart';
import '../components/setup_loading_component.dart';
import '../components/setup_success_component.dart';
import '../controllers/setup_controller.dart';
import '../controllers/setup_store.dart';

class SetupPage extends StatefulWidget {
  const SetupPage({
    super.key,
    required this.controller,
  });

  final SetupController controller;

  @override
  State<SetupPage> createState() => _SetupPageState();
}

class _SetupPageState extends State<SetupPage> {
  SetupController get controller => widget.controller;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback(
      (timeStamp) {
        controller.init();
      },
    );
  }

  Future<void> _addToLibrary() async {
    final addedGame = await controller.addToLibrary();

    _leaveSetup(hasAddedGame: addedGame != null);
  }

  Future<void> _justPlay() async {
    final hasStarted = await controller.justPlay();

    _leaveSetup(hasAddedGame: false, hasLeft: hasStarted);
  }

  Future<void> _addAndPlay() async {
    final hasStarted = await controller.addAndPlay();

    _leaveSetup(hasAddedGame: true, hasLeft: hasStarted);
  }

  void _leaveSetup({required bool hasAddedGame, bool hasLeft = true}) {
    if (hasLeft == false || !mounted) {
      return;
    }

    final hasGoneBack = context.maybePop(hasAddedGame);

    if (hasGoneBack == false) {
      context.goToRoute(LibraryRoute());
    }
  }

  Future<void> _chooseIcon() =>
      controller.iconController.chooseIcon(typeLabel: context.l10n.images);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(context.l10n.set_up),
      ),
      body: ListenableBuilder(
        listenable: controller.store,
        builder: (context, child) {
          final store = controller.store;

          return switch (store.state) {
            SetupStoreInitialState() => const Offstage(),
            SetupStoreLoadingState() => const SetupLoadingComponent(),
            final SetupStoreSuccessState successState => SetupSuccessComponent(
              state: successState,
              store: store,
              onTabSelected: controller.selectTab,
              onLookForIcon: controller.iconController.lookForIcon,
              onChooseIcon: _chooseIcon,
              onCopiesToGamesFolderChanged:
                  controller.chooseToCopyToGamesFolder,
              onChangeGamesFolder: controller.changeGamesFolder,
              onShowInFiles: controller.showInFiles,
              onRunnerSelected: controller.selectRunner,
              onFindRunners: controller.findRunners,
              onAndroidEnvironmentSelected: controller.selectAndroidEnvironment,
              onFindAndroidEnvironments: controller.findAndroidEnvironments,
              onWindowModeChanged:
                  controller.launchOptionsController.chooseWindowMode,
              onWindowSizeChosen:
                  controller.launchOptionsController.chooseWindowSize,
              onUsesMangoHudChanged:
                  controller.launchOptionsController.chooseToUseMangoHud,
              onUsesGameModeChanged:
                  controller.launchOptionsController.chooseToUseGameMode,
              onAddToLibrary: _addToLibrary,
              onJustPlay: _justPlay,
              onAddAndPlay: _addAndPlay,
            ),
            SetupStoreFailureState(:final failure) => SetupFailureComponent(
              failure: failure,
            ),
          };
        },
      ),
    );
  }
}
