import '../../../domain/dto/entities/android/apk_info_entity.dart';

class ApkInfoModel {
  const ApkInfoModel({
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

  ApkInfoEntity toEntity() => ApkInfoEntity(
    packageName: packageName,
    abis: abis,
    usesPlayServices: usesPlayServices,
    versionName: versionName,
    minSdk: minSdk,
    targetSdk: targetSdk,
  );
}
