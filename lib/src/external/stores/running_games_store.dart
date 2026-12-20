import 'dart:async';

import 'package:platform_io/platform_io.dart';

class RunningGamesStore {
  final Map<String, StartedProcessEntity> processesByGameId = {};

  final Set<String> startingGameIds = {};

  final StreamController<Set<String>> runningGameIdsChanges =
      StreamController.broadcast();

  Set<String> get runningGameIds => {
    ...processesByGameId.keys,
    ...startingGameIds,
  };

  void announceRunningGameIds() => runningGameIdsChanges.add(runningGameIds);
}
