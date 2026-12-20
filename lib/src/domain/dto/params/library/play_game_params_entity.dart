import '../../entities/library/game_file_kind_enum.dart';
import '../../entities/library/game_launch_options_entity.dart';

class PlayGameParamsEntity {
  const PlayGameParamsEntity({
    required this.gameId,
    required this.path,
    required this.kind,
    this.runnerFolder,
    this.androidEnvironmentId,
    this.androidPackageName,
    this.launchOptions = const GameLaunchOptionsEntity(),
  });

  final String gameId;
  final String path;
  final GameFileKindEnum kind;
  final String? runnerFolder;
  final String? androidEnvironmentId;
  final String? androidPackageName;
  final GameLaunchOptionsEntity launchOptions;

  bool get hasWhatItNeeds => switch (kind) {
    GameFileKindEnum.windows => runnerFolder != null,
    GameFileKindEnum.android =>
      androidEnvironmentId != null && androidPackageName != null,
  };
}
