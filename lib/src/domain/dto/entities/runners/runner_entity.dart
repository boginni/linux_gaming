import 'runner_kind_enum.dart';
import 'runner_location_enum.dart';

class RunnerEntity {
  const RunnerEntity({
    required this.name,
    required this.folder,
    required this.kind,
    required this.location,
    this.version,
  });

  final String name;
  final String folder;
  final RunnerKindEnum kind;
  final RunnerLocationEnum location;
  final String? version;

  bool get isInAppFolder => location == RunnerLocationEnum.appFolder;

  /// Compares [name]s with their numbers as numbers: `GE-Proton11-9` before
  /// `GE-Proton11-18`.
  int compareNameReadingNumbers(RunnerEntity otherRunner) {
    final numbersOrText = RegExp(r'\d+|\D+');
    final nameParts = [
      for (final match in numbersOrText.allMatches(name)) match.group(0) ?? '',
    ];
    final otherNameParts = [
      for (final match in numbersOrText.allMatches(otherRunner.name))
        match.group(0) ?? '',
    ];
    final sharedPartCount = nameParts.length < otherNameParts.length
        ? nameParts.length
        : otherNameParts.length;

    for (var index = 0; index < sharedPartCount; index++) {
      final part = nameParts[index];
      final otherPart = otherNameParts[index];
      final number = int.tryParse(part);
      final otherNumber = int.tryParse(otherPart);
      final partComparison = number != null && otherNumber != null
          ? number.compareTo(otherNumber)
          : part.compareTo(otherPart);

      if (partComparison != 0) {
        return partComparison;
      }
    }

    return nameParts.length.compareTo(otherNameParts.length);
  }
}
