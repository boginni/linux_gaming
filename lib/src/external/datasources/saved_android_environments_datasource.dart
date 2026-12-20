import 'package:shared_preferences/shared_preferences.dart';

import '../../domain/dto/entities/android/found_android_environments_entity.dart';
import '../dto/models/found_android_environments_model.dart';

class SavedAndroidEnvironmentsDatasource {
  const SavedAndroidEnvironmentsDatasource(
    this.preferences, {
    this.environmentsKey = 'android_environments',
  });

  final SharedPreferencesAsync preferences;
  final String environmentsKey;

  Future<FoundAndroidEnvironmentsEntity?> getEnvironments() async {
    final environmentsJson = await preferences.getString(environmentsKey);

    if (environmentsJson == null) {
      return null;
    }

    return FoundAndroidEnvironmentsModel.fromJsonText(environmentsJson);
  }

  Future<void> saveEnvironments(FoundAndroidEnvironmentsEntity environments) =>
      preferences.setString(
        environmentsKey,
        FoundAndroidEnvironmentsModel(environments).toJsonText(),
      );
}
