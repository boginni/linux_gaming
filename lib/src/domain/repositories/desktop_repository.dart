import 'package:error_handler_with_result/error_handler_with_result.dart';

abstract interface class DesktopRepository {
  Future<Result<void>> showInFiles(String path);

  Future<Result<void>> copyText(String text);

  Future<Result<void>> openLink(String url);
}
