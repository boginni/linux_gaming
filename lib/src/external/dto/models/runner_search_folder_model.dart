import '../../../domain/dto/entities/runners/runner_location_enum.dart';

class RunnerSearchFolderModel {
  const RunnerSearchFolderModel({
    required this.path,
    required this.location,
  });

  final String path;
  final RunnerLocationEnum location;
}
