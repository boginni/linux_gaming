import 'dart:typed_data';

import 'package:error_handler_with_result/error_handler_with_result.dart';

abstract interface class GameIconRepository {
  Future<Result<Uint8List?>> extractIconOf(String gameFilePath);
}
