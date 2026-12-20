import 'dart:typed_data';

class GameFileIconStore {
  final Map<String, Uint8List?> iconsByPath = {};
  final Set<String> libraryGamePaths = {};
}
