import 'package:error_handler_with_result/error_handler_with_result.dart';

import '../dto/params/library/play_game_params_entity.dart';

abstract interface class GameLaunchRepository {
  Future<Result<void>> play(PlayGameParamsEntity params);

  Set<String> get runningGameIds;

  Stream<Set<String>> watchRunningGameIds();
}
