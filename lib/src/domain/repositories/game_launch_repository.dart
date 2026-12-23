import 'package:error_handler_with_result/error_handler_with_result.dart';

import '../dto/params/library/play_game_params_entity.dart';

abstract interface class GameLaunchRepository {
  Future<Result<void>> play(PlayGameParamsEntity params);

  /// Returns the terminal command [play] runs, or null without a runner.
  Future<Result<String?>> describeLaunchCommand(PlayGameParamsEntity params);

  Stream<Set<String>> watchRunningGameIds();
}
