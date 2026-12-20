import 'package:platform_io/platform_io.dart';

import '../dto/models/linux_distribution_family_enum.dart';
import '../dto/models/os_release_model.dart';

class LinuxDistributionDatasource {
  const LinuxDistributionDatasource(
    this.files, {
    this.osReleaseFile = '/etc/os-release',
  });

  final FileSystemDatasource files;
  final String osReleaseFile;

  Future<LinuxDistributionFamilyEnum> readFamily() async {
    if (files.fileExists(osReleaseFile) == false) {
      return LinuxDistributionFamilyEnum.other;
    }

    return OsReleaseModel.fromText(
      await files.readString(osReleaseFile),
    ).family;
  }
}
