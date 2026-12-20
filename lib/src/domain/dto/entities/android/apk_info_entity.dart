import 'android_environment_entity.dart';
import 'android_environment_warning_enum.dart';

class ApkInfoEntity {
  const ApkInfoEntity({
    required this.packageName,
    required this.abis,
    required this.usesPlayServices,
    this.versionName,
    this.minSdk,
    this.targetSdk,
  });

  final String packageName;

  final List<String> abis;
  final bool usesPlayServices;
  final String? versionName;
  final int? minSdk;
  final int? targetSdk;

  bool canRunOn(AndroidEnvironmentEntity environment) {
    final minSdk = this.minSdk;
    final apiLevel = environment.apiLevel;

    if (minSdk == null || apiLevel == null) {
      return true;
    }

    return apiLevel >= minSdk;
  }

  List<AndroidEnvironmentWarningEnum> warningsOn(
    AndroidEnvironmentEntity environment,
  ) {
    final hasNativeCode = abis.isNotEmpty;
    final sharesAnAbi = abis.any(environment.abis.contains);
    final needsArmTranslation = hasNativeCode && sharesAnAbi == false;
    final lacksPlayServices =
        usesPlayServices && environment.hasPlayStore == false;

    return [
      if (needsArmTranslation)
        AndroidEnvironmentWarningEnum.needsArmTranslation,
      if (lacksPlayServices) AndroidEnvironmentWarningEnum.lacksPlayServices,
    ];
  }

  /// Picks from [environments], preferring ones without [warningsOn] results.
  ///
  /// QUIRK: emulators come before Waydroid in [environments], so they win.
  AndroidEnvironmentEntity? recommendedEnvironmentIn(
    List<AndroidEnvironmentEntity> environments,
  ) {
    final runnableEnvironments = environments.where(canRunOn);
    final environmentsWithoutWarnings = runnableEnvironments.where(
      (environment) => warningsOn(environment).isEmpty,
    );

    return environmentsWithoutWarnings.firstOrNull ??
        runnableEnvironments.firstOrNull;
  }
}
