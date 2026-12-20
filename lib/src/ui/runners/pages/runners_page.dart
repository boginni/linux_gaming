import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

import '../../../domain/dto/entities/runners/runner_entity.dart';
import '../components/remove_runner_copy_dialog.dart';
import '../components/runners_empty_component.dart';
import '../components/runners_failure_component.dart';
import '../components/runners_loading_component.dart';
import '../components/runners_success_component.dart';
import '../controllers/runners_controller.dart';
import '../controllers/runners_store.dart';

class RunnersPage extends StatefulWidget {
  const RunnersPage({
    super.key,
    required this.controller,
  });

  final RunnersController controller;

  @override
  State<RunnersPage> createState() => _RunnersPageState();
}

class _RunnersPageState extends State<RunnersPage> {
  RunnersController get controller => widget.controller;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback(
      (timeStamp) {
        controller.init();
      },
    );
  }

  Future<void> _confirmRemoveCopy(RunnerEntity runner) async {
    final hasConfirmed = await showDialog<bool>(
      context: context,
      builder: (context) {
        return RemoveRunnerCopyDialog(runnerName: runner.name);
      },
    );

    if (hasConfirmed ?? false) {
      await controller.removeCopy(runner);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.runners),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: FilledButton.tonalIcon(
              onPressed: controller.findRunners,
              icon: const Icon(Icons.search),
              label: Text(l10n.find_runners),
            ),
          ),
        ],
      ),
      body: ListenableBuilder(
        listenable: controller.store,
        builder: (context, child) {
          final store = controller.store;

          return switch (store.state) {
            RunnersStoreInitialState() => const Offstage(),
            RunnersStoreLoadingState() => const RunnersLoadingComponent(),
            RunnersStoreEmptyState(:final hasSearched) => RunnersEmptyComponent(
              hasSearched: hasSearched,
              onFindRunners: controller.findRunners,
            ),
            RunnersStoreSuccessState(:final foundRunners) =>
              RunnersSuccessComponent(
                foundRunners: foundRunners,
                appRunnersFolder: store.appRunnersFolder,
                busyRunnerFolders: store.copyingRunnerFolders,
                onCopyToAppFolder: controller.copyToAppFolder,
                onRemoveCopy: _confirmRemoveCopy,
                onShowInFiles: controller.showInFiles,
              ),
            RunnersStoreFailureState(:final failure) => RunnersFailureComponent(
              failure: failure,
            ),
          };
        },
      ),
    );
  }
}
