import 'package:path/path.dart' as p;

import '../../../domain/dto/entities/library/game_file_kind_enum.dart';

class GameFilePathModel {
  const GameFilePathModel(this.path);

  final String path;

  String get extension => p.extension(path).toLowerCase();

  GameFileKindEnum? get kind => switch (extension) {
    '.exe' => GameFileKindEnum.windows,
    '.apk' => GameFileKindEnum.android,
    _ => null,
  };

  String get nameWithoutExtension => p.basenameWithoutExtension(path);

  String get folder => p.dirname(path);

  String movedTo(String targetFolder) => p.join(targetFolder, p.basename(path));
}
