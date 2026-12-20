import 'package:flutter_test/flutter_test.dart';
import 'package:linux_gaming/src/domain/dto/entities/runners/runner_entity.dart';
import 'package:linux_gaming/src/domain/dto/entities/runners/runner_kind_enum.dart';
import 'package:linux_gaming/src/domain/dto/entities/runners/runner_location_enum.dart';

RunnerEntity runnerNamed(String name) => RunnerEntity(
  name: name,
  folder: '/runners/$name',
  kind: RunnerKindEnum.proton,
  location: RunnerLocationEnum.steam,
);

void main() {
  test(
    'given GE-Proton11-9 and GE-Proton11-18 when comparing names then 9 comes first',
    () {
      final olderRunner = runnerNamed('GE-Proton11-9');
      final newerRunner = runnerNamed('GE-Proton11-18');

      expect(olderRunner.compareNameReadingNumbers(newerRunner), lessThan(0));
      expect(
        newerRunner.compareNameReadingNumbers(olderRunner),
        greaterThan(0),
      );
    },
  );

  test(
    'given a name that continues another when comparing names then the shorter comes first',
    () {
      final shorterRunner = runnerNamed('GE-Proton11-18');
      final longerRunner = runnerNamed('GE-Proton11-18-x86_64');

      expect(
        shorterRunner.compareNameReadingNumbers(longerRunner),
        lessThan(0),
      );
    },
  );

  test('given the same name when comparing names then they are equal', () {
    expect(
      runnerNamed('UMU-Proton-10.0-4').compareNameReadingNumbers(
        runnerNamed('UMU-Proton-10.0-4'),
      ),
      0,
    );
  });
}
