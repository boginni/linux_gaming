import 'setup_step_enum.dart';

class SetupCommandEntity {
  const SetupCommandEntity({required this.step, required this.command});

  final SetupStepEnum step;
  final String command;

  bool get needsRoot => command.contains('sudo ');

  bool get isLink => command.startsWith('https://');
}
