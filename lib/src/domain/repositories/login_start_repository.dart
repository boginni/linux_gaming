import 'package:error_handler_with_result/error_handler_with_result.dart';

abstract interface class LoginStartRepository {
  Future<Result<void>> setStartsAtLogin(bool shouldStartAtLogin);
}
