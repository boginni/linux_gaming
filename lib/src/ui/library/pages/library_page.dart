import 'package:app_l10n/app_l10n.dart';
import 'package:custom_go_router/custom_go_router.dart';
import 'package:flutter/material.dart';

import '../../../domain/dto/entities/library/library_game_entity.dart';
import '../../setup/setup_route.dart';
import '../components/library_empty_component.dart';
import '../components/library_failure_component.dart';
import '../components/library_loading_component.dart';
import '../components/library_success_component.dart';
import '../controllers/library_controller.dart';
import '../controllers/library_store.dart';

class LibraryPage extends StatefulWidget {
  const LibraryPage({
    super.key,
    required this.controller,
  });

  final LibraryController controller;

  @override
  State<LibraryPage> createState() => _LibraryPageState();
}

class _LibraryPageState extends State<LibraryPage> {
  LibraryController get controller => widget.controller;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback(
      (timeStamp) {
        controller.init();
      },
    );
  }

  Future<void> _chooseGameFileToSetUp() async {
    final gameFile = await controller.pickGameFile(
      typeLabel: context.l10n.games_and_apps,
    );

    if (gameFile == null || !mounted) {
      return;
    }

    await _openSetup(gameFile.path);
  }

  Future<void> _playGame(LibraryGameEntity game) async {
    if (game.canBePlayed) {
      await controller.play(game);

      return;
    }

    await _openSetup(game.path);
  }

  Future<void> _openSetup(String gameFilePath) async {
    final hasAddedGame = await context.pushRoute<bool>(
      SetupRoute(path: gameFilePath),
    );

    if (hasAddedGame ?? false) {
      await controller.loadGames();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.library),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: FilledButton.tonalIcon(
              onPressed: _chooseGameFileToSetUp,
              icon: const Icon(Icons.add),
              label: Text(l10n.add_game),
            ),
          ),
        ],
      ),
      body: ListenableBuilder(
        listenable: controller.store,
        builder: (context, child) {
          final store = controller.store;

          return switch (store.state) {
            LibraryStoreInitialState() => const Offstage(),
            LibraryStoreLoadingState() => const LibraryLoadingComponent(),
            LibraryStoreEmptyState() => LibraryEmptyComponent(
              onChooseGameFile: _chooseGameFileToSetUp,
            ),
            LibraryStoreSuccessState(:final games) => LibrarySuccessComponent(
              games: games,
              runningGameIds: store.runningGameIds,
              onPlay: _playGame,
              onSetUp: (game) => _openSetup(game.path),
              onRemove: controller.removeGame,
              onShowInFiles: controller.showInFiles,
            ),
            LibraryStoreFailureState() => const LibraryFailureComponent(),
          };
        },
      ),
    );
  }
}
