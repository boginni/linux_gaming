import 'dart:async';

import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:flutter/foundation.dart';

import '../../../domain/dto/entities/library/library_game_entity.dart';

class LibraryStore extends ChangeNotifier
    implements ValueListenable<LibraryStoreState> {
  LibraryStoreState _state = LibraryStoreState.initial();
  Set<String> _runningGameIds = const {};
  StreamSubscription<Set<String>>? runningGamesSubscription;

  LibraryStoreState get state => _state;

  set state(LibraryStoreState newState) {
    _state = newState;
    notifyListeners();
  }

  Set<String> get runningGameIds => _runningGameIds;

  set runningGameIds(Set<String> runningGameIds) {
    _runningGameIds = runningGameIds;
    notifyListeners();
  }

  @override
  LibraryStoreState get value => _state;

  @override
  void dispose() {
    unawaited(runningGamesSubscription?.cancel());
    super.dispose();
  }
}

sealed class LibraryStoreState {
  const LibraryStoreState();

  factory LibraryStoreState.initial() = LibraryStoreInitialState;

  factory LibraryStoreState.loading() = LibraryStoreLoadingState;

  factory LibraryStoreState.empty() = LibraryStoreEmptyState;

  factory LibraryStoreState.success(List<LibraryGameEntity> games) =
      LibraryStoreSuccessState;

  factory LibraryStoreState.failure(Failure failure) = LibraryStoreFailureState;
}

class LibraryStoreInitialState extends LibraryStoreState {
  const LibraryStoreInitialState();
}

class LibraryStoreLoadingState extends LibraryStoreState {
  const LibraryStoreLoadingState();
}

class LibraryStoreEmptyState extends LibraryStoreState {
  const LibraryStoreEmptyState();
}

class LibraryStoreSuccessState extends LibraryStoreState {
  const LibraryStoreSuccessState(this.games);

  final List<LibraryGameEntity> games;
}

class LibraryStoreFailureState extends LibraryStoreState {
  const LibraryStoreFailureState(this.failure);

  final Failure failure;
}
