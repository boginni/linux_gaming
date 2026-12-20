import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:flutter/foundation.dart';

import '../../../domain/dto/entities/runners/found_runners_entity.dart';

class RunnersStore extends ChangeNotifier
    implements ValueListenable<RunnersStoreState> {
  RunnersStoreState _state = RunnersStoreState.initial();
  Set<String> _copyingRunnerFolders = const {};
  String? _appRunnersFolder;

  RunnersStoreState get state => _state;

  set state(RunnersStoreState newState) {
    _state = newState;
    notifyListeners();
  }

  Set<String> get copyingRunnerFolders => _copyingRunnerFolders;

  set copyingRunnerFolders(Set<String> copyingRunnerFolders) {
    _copyingRunnerFolders = copyingRunnerFolders;
    notifyListeners();
  }

  String? get appRunnersFolder => _appRunnersFolder;

  set appRunnersFolder(String? appRunnersFolder) {
    _appRunnersFolder = appRunnersFolder;
    notifyListeners();
  }

  @override
  RunnersStoreState get value => _state;
}

sealed class RunnersStoreState {
  const RunnersStoreState();

  factory RunnersStoreState.initial() = RunnersStoreInitialState;

  factory RunnersStoreState.loading() = RunnersStoreLoadingState;

  factory RunnersStoreState.empty({required bool hasSearched}) =
      RunnersStoreEmptyState;

  factory RunnersStoreState.success(FoundRunnersEntity foundRunners) =
      RunnersStoreSuccessState;

  factory RunnersStoreState.failure(Failure failure) = RunnersStoreFailureState;
}

class RunnersStoreInitialState extends RunnersStoreState {
  const RunnersStoreInitialState();
}

class RunnersStoreLoadingState extends RunnersStoreState {
  const RunnersStoreLoadingState();
}

class RunnersStoreEmptyState extends RunnersStoreState {
  const RunnersStoreEmptyState({required this.hasSearched});

  final bool hasSearched;
}

class RunnersStoreSuccessState extends RunnersStoreState {
  const RunnersStoreSuccessState(this.foundRunners);

  final FoundRunnersEntity foundRunners;
}

class RunnersStoreFailureState extends RunnersStoreState {
  const RunnersStoreFailureState(this.failure);

  final Failure failure;
}
