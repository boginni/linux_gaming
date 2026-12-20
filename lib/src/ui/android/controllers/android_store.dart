import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:flutter/foundation.dart';

import '../../../domain/dto/entities/android/found_android_environments_entity.dart';
import 'emulator_launch_options_store.dart';

class AndroidStore extends ChangeNotifier
    implements ValueListenable<AndroidStoreState> {
  AndroidStoreState _state = AndroidStoreState.initial();
  Set<String> _startingEnvironmentIds = const {};
  Set<String> _runningEnvironmentIds = const {};
  Set<String> _stoppingEnvironmentIds = const {};
  Map<String, int> _countdownSecondsByEnvironmentId = const {};

  final emulatorLaunchOptions = EmulatorLaunchOptionsStore();

  AndroidStoreState get state => _state;

  set state(AndroidStoreState newState) {
    _state = newState;
    notifyListeners();
  }

  Set<String> get startingEnvironmentIds => _startingEnvironmentIds;

  set startingEnvironmentIds(Set<String> startingEnvironmentIds) {
    _startingEnvironmentIds = startingEnvironmentIds;
    notifyListeners();
  }

  Set<String> get runningEnvironmentIds => _runningEnvironmentIds;

  set runningEnvironmentIds(Set<String> runningEnvironmentIds) {
    _runningEnvironmentIds = runningEnvironmentIds;
    notifyListeners();
  }

  Set<String> get stoppingEnvironmentIds => _stoppingEnvironmentIds;

  set stoppingEnvironmentIds(Set<String> stoppingEnvironmentIds) {
    _stoppingEnvironmentIds = stoppingEnvironmentIds;
    notifyListeners();
  }

  Map<String, int> get countdownSecondsByEnvironmentId =>
      _countdownSecondsByEnvironmentId;

  set countdownSecondsByEnvironmentId(
    Map<String, int> countdownSecondsByEnvironmentId,
  ) {
    _countdownSecondsByEnvironmentId = countdownSecondsByEnvironmentId;
    notifyListeners();
  }

  @override
  AndroidStoreState get value => _state;

  @override
  void dispose() {
    emulatorLaunchOptions.dispose();
    super.dispose();
  }
}

sealed class AndroidStoreState {
  const AndroidStoreState();

  factory AndroidStoreState.initial() = AndroidStoreInitialState;

  factory AndroidStoreState.loading() = AndroidStoreLoadingState;

  factory AndroidStoreState.empty() = AndroidStoreEmptyState;

  factory AndroidStoreState.success(
    FoundAndroidEnvironmentsEntity foundEnvironments,
  ) = AndroidStoreSuccessState;

  factory AndroidStoreState.failure(Failure failure) = AndroidStoreFailureState;
}

class AndroidStoreInitialState extends AndroidStoreState {
  const AndroidStoreInitialState();
}

class AndroidStoreLoadingState extends AndroidStoreState {
  const AndroidStoreLoadingState();
}

class AndroidStoreEmptyState extends AndroidStoreState {
  const AndroidStoreEmptyState();
}

class AndroidStoreSuccessState extends AndroidStoreState {
  const AndroidStoreSuccessState(this.foundEnvironments);

  final FoundAndroidEnvironmentsEntity foundEnvironments;
}

class AndroidStoreFailureState extends AndroidStoreState {
  const AndroidStoreFailureState(this.failure);

  final Failure failure;
}
