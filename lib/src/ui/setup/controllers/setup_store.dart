import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import '../../../domain/dto/entities/android/apk_info_entity.dart';
import '../../../domain/dto/entities/android/found_android_environments_entity.dart';
import '../../../domain/dto/entities/library/copy_progress_entity.dart';
import '../../../domain/dto/entities/library/game_file_entity.dart';
import '../../../domain/dto/entities/library/game_folder_summary_entity.dart';
import '../../../domain/dto/entities/library/window_mode_enum.dart';
import '../../../domain/dto/entities/runners/found_runners_entity.dart';
import 'setup_tab_enum.dart';

class SetupStore extends ChangeNotifier
    implements ValueListenable<SetupStoreState> {
  SetupStoreState _state = SetupStoreState.initial();
  bool _copiesToGamesFolder = false;
  String? _gamesFolder;
  String? _selectedRunnerFolder;
  String? _selectedAndroidEnvironmentId;
  Uint8List? _icon;
  WindowModeEnum _windowMode = WindowModeEnum.likeTheGameWants;
  bool _usesMangoHud = false;
  bool _usesGameMode = false;
  SetupTabEnum _selectedTab = SetupTabEnum.general;
  bool _isLookingForIcon = false;

  final nameInLibrary = TextEditingController();
  final windowWidth = TextEditingController(text: '1920');
  final windowHeight = TextEditingController(text: '1080');
  final launchArguments = TextEditingController();
  final environmentVariableLines = TextEditingController();
  final launchCommandPreview = TextEditingController();

  SetupStoreState get state => _state;

  set state(SetupStoreState newState) {
    _state = newState;
    notifyListeners();
  }

  bool get copiesToGamesFolder => _copiesToGamesFolder;

  set copiesToGamesFolder(bool shouldCopyToGamesFolder) {
    _copiesToGamesFolder = shouldCopyToGamesFolder;
    notifyListeners();
  }

  String? get gamesFolder => _gamesFolder;

  set gamesFolder(String? gamesFolder) {
    _gamesFolder = gamesFolder;
    notifyListeners();
  }

  String? get selectedRunnerFolder => _selectedRunnerFolder;

  set selectedRunnerFolder(String? selectedRunnerFolder) {
    _selectedRunnerFolder = selectedRunnerFolder;
    notifyListeners();
  }

  String? get selectedAndroidEnvironmentId => _selectedAndroidEnvironmentId;

  set selectedAndroidEnvironmentId(String? selectedAndroidEnvironmentId) {
    _selectedAndroidEnvironmentId = selectedAndroidEnvironmentId;
    notifyListeners();
  }

  Uint8List? get icon => _icon;

  set icon(Uint8List? icon) {
    _icon = icon;
    notifyListeners();
  }

  WindowModeEnum get windowMode => _windowMode;

  set windowMode(WindowModeEnum windowMode) {
    _windowMode = windowMode;
    notifyListeners();
  }

  bool get usesMangoHud => _usesMangoHud;

  set usesMangoHud(bool shouldUseMangoHud) {
    _usesMangoHud = shouldUseMangoHud;
    notifyListeners();
  }

  bool get usesGameMode => _usesGameMode;

  set usesGameMode(bool shouldUseGameMode) {
    _usesGameMode = shouldUseGameMode;
    notifyListeners();
  }

  bool get isLookingForIcon => _isLookingForIcon;

  set isLookingForIcon(bool isLookingForIcon) {
    _isLookingForIcon = isLookingForIcon;
    notifyListeners();
  }

  SetupTabEnum get selectedTab => _selectedTab;

  set selectedTab(SetupTabEnum selectedTab) {
    _selectedTab = selectedTab;
    notifyListeners();
  }

  @override
  SetupStoreState get value => _state;

  @override
  void dispose() {
    nameInLibrary.dispose();
    windowWidth.dispose();
    windowHeight.dispose();
    launchArguments.dispose();
    environmentVariableLines.dispose();
    launchCommandPreview.dispose();
    super.dispose();
  }
}

sealed class SetupStoreState {
  const SetupStoreState();

  factory SetupStoreState.initial() = SetupStoreInitialState;

  factory SetupStoreState.loading() = SetupStoreLoadingState;

  factory SetupStoreState.success(GameFileEntity gameFile) =
      SetupStoreSuccessState;

  factory SetupStoreState.failure(Failure failure) = SetupStoreFailureState;
}

class SetupStoreInitialState extends SetupStoreState {
  const SetupStoreInitialState();
}

class SetupStoreLoadingState extends SetupStoreState {
  const SetupStoreLoadingState();
}

class SetupStoreSuccessState extends SetupStoreState {
  const SetupStoreSuccessState(
    this.gameFile, {
    this.foundRunners,
    this.apkInfo,
    this.foundAndroidEnvironments,
    this.runningAndroidEnvironmentIds = const {},
    this.folderSummary,
    this.copyProgress,
    this.isSearching = false,
    this.isWorking = false,
    this.isInLibrary = false,
    this.actionFailure,
  });

  final GameFileEntity gameFile;

  final FoundRunnersEntity? foundRunners;
  final ApkInfoEntity? apkInfo;

  final FoundAndroidEnvironmentsEntity? foundAndroidEnvironments;
  final Set<String> runningAndroidEnvironmentIds;
  final GameFolderSummaryEntity? folderSummary;
  final CopyProgressEntity? copyProgress;
  final bool isSearching;

  final bool isWorking;
  final bool isInLibrary;

  /// A failure kept until the next change; [copyWith] forgets it.
  final Failure? actionFailure;

  SetupStoreSuccessState copyWith({
    FoundRunnersEntity? foundRunners,
    ApkInfoEntity? apkInfo,
    FoundAndroidEnvironmentsEntity? foundAndroidEnvironments,
    Set<String>? runningAndroidEnvironmentIds,
    GameFolderSummaryEntity? folderSummary,
    CopyProgressEntity? copyProgress,
    bool? isSearching,
    bool? isWorking,
    bool? isInLibrary,
    Failure? actionFailure,
  }) => SetupStoreSuccessState(
    gameFile,
    foundRunners: foundRunners ?? this.foundRunners,
    apkInfo: apkInfo ?? this.apkInfo,
    foundAndroidEnvironments:
        foundAndroidEnvironments ?? this.foundAndroidEnvironments,
    runningAndroidEnvironmentIds:
        runningAndroidEnvironmentIds ?? this.runningAndroidEnvironmentIds,
    folderSummary: folderSummary ?? this.folderSummary,
    copyProgress: copyProgress ?? this.copyProgress,
    isSearching: isSearching ?? this.isSearching,
    isWorking: isWorking ?? this.isWorking,
    isInLibrary: isInLibrary ?? this.isInLibrary,
    actionFailure: actionFailure,
  );
}

class SetupStoreFailureState extends SetupStoreState {
  const SetupStoreFailureState(this.failure);

  final Failure failure;
}
