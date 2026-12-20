import 'linux_distribution_family_enum.dart';

class OsReleaseModel {
  const OsReleaseModel(this.distributionIds);

  /// Reads `ID` and `ID_LIKE` from `/etc/os-release`'s [osReleaseText].
  factory OsReleaseModel.fromText(String osReleaseText) {
    final idPattern = RegExp(r'^(ID|ID_LIKE)="?([^"\n]*)"?$', multiLine: true);
    final distributionIds = [
      for (final match in idPattern.allMatches(osReleaseText))
        ...?match.group(2)?.split(' '),
    ];

    return OsReleaseModel(distributionIds);
  }

  final List<String> distributionIds;

  LinuxDistributionFamilyEnum get family {
    final isDebianFamily = distributionIds.any({'debian', 'ubuntu'}.contains);
    final isFedoraFamily = distributionIds.any({'fedora', 'rhel'}.contains);
    final isArchFamily = distributionIds.contains('arch');

    if (isDebianFamily) {
      return LinuxDistributionFamilyEnum.debian;
    }

    if (isFedoraFamily) {
      return LinuxDistributionFamilyEnum.fedora;
    }

    if (isArchFamily) {
      return LinuxDistributionFamilyEnum.arch;
    }

    return LinuxDistributionFamilyEnum.other;
  }
}
