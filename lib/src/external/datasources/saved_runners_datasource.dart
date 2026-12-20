import 'package:shared_preferences/shared_preferences.dart';

import '../../domain/dto/entities/runners/found_runners_entity.dart';
import '../dto/models/found_runners_model.dart';

class SavedRunnersDatasource {
  const SavedRunnersDatasource(
    this.preferences, {
    this.runnersKey = 'runners',
  });

  final SharedPreferencesAsync preferences;
  final String runnersKey;

  Future<FoundRunnersEntity?> getRunners() async {
    final runnersJson = await preferences.getString(runnersKey);

    if (runnersJson == null) {
      return null;
    }

    return FoundRunnersModel.fromJsonText(runnersJson);
  }

  Future<void> saveRunners(FoundRunnersEntity foundRunners) =>
      preferences.setString(
        runnersKey,
        FoundRunnersModel(foundRunners).toJsonText(),
      );
}
