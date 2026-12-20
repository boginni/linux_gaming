import 'runner_entity.dart';
import 'runner_kind_enum.dart';

class FoundRunnersEntity {
  const FoundRunnersEntity({
    required this.runners,
    this.umuLauncherVersion,
  });

  final List<RunnerEntity> runners;

  final String? umuLauncherVersion;

  bool get hasUmuLauncher => umuLauncherVersion != null;

  /// The first Proton in [runners] when `umu-run` exists, else Wine.
  ///
  /// QUIRK: [runners] come newest first, the app folder's before Steam's.
  RunnerEntity? get recommendedRunner {
    final protonRunners = runners.where(
      (runner) => runner.kind == RunnerKindEnum.proton,
    );
    final wineRunners = runners.where(
      (runner) => runner.kind == RunnerKindEnum.wine,
    );

    if (hasUmuLauncher && protonRunners.isNotEmpty) {
      return protonRunners.first;
    }

    return wineRunners.firstOrNull;
  }

  List<RunnerEntity> get usableRunners => runners
      .where((runner) => hasUmuLauncher || runner.kind == RunnerKindEnum.wine)
      .toList();
}
