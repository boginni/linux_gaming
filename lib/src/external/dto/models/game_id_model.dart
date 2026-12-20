import 'package:path/path.dart' as p;

/// A [GameIdModel] is a readable game id, stable between runs.
///
/// QUIRK: the hash is FNV-1a on 32 bits. Its prime, 2^24 + 0x193, is applied
/// in two parts so no product passes the web's 53-bit integers.
class GameIdModel {
  const GameIdModel(this.path);

  final String path;

  String get id {
    final readableName = p
        .basenameWithoutExtension(path)
        .toLowerCase()
        .replaceAll(RegExp('[^a-z0-9]+'), '-');
    var pathHash = 0x811C9DC5;

    for (final codeUnit in path.codeUnits) {
      final mixedHash = pathHash ^ codeUnit;
      final shiftedPart = (mixedHash << 24) & 0xFFFFFFFF;

      pathHash = (mixedHash * 0x193 + shiftedPart) & 0xFFFFFFFF;
    }

    return '$readableName-${pathHash.toRadixString(16).padLeft(8, '0')}';
  }
}
