import 'package:shared_preferences/shared_preferences.dart';

import '../../domain/dto/entities/android/emulator_launch_options_entity.dart';
import '../dto/models/emulator_launch_options_model.dart';

class EmulatorLaunchOptionsDatasource {
  const EmulatorLaunchOptionsDatasource(
    this.preferences, {
    this.optionsKey = 'emulator_launch_options',
  });

  final SharedPreferencesAsync preferences;
  final String optionsKey;

  Future<Map<String, EmulatorLaunchOptionsEntity>> getAllOptions() async {
    final optionsJsonText = await preferences.getString(optionsKey);

    if (optionsJsonText == null) {
      return const {};
    }

    return EmulatorLaunchOptionsModel.mapFromJsonText(optionsJsonText);
  }

  Future<EmulatorLaunchOptionsEntity> getOptions(String environmentId) async {
    final allOptions = await getAllOptions();

    return allOptions[environmentId] ?? const EmulatorLaunchOptionsEntity();
  }

  Future<void> saveOptions(
    String environmentId,
    EmulatorLaunchOptionsEntity launchOptions,
  ) async {
    final allOptions = await getAllOptions();

    await preferences.setString(
      optionsKey,
      EmulatorLaunchOptionsModel.mapToJsonText({
        ...allOptions,
        environmentId: launchOptions,
      }),
    );
  }
}
