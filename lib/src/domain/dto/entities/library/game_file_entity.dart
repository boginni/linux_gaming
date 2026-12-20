import 'game_file_kind_enum.dart';

class GameFileEntity {
  const GameFileEntity({
    required this.id,
    required this.path,
    required this.name,
    required this.folder,
    required this.kind,
    this.byteCount = 0,
  });

  final String id;
  final String path;
  final String name;
  final String folder;
  final GameFileKindEnum kind;
  final int byteCount;
}
