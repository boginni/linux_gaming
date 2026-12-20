import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:platform_io/platform_io.dart';

import '../../domain/repositories/login_start_repository.dart';
import '../datasources/login_start_datasource.dart';

class LoginStartRepositoryImpl implements LoginStartRepository {
  const LoginStartRepositoryImpl(this.datasource, this.host);

  final LoginStartDatasource datasource;
  final HostPlatformDatasource host;

  @override
  Future<Result<void>> setStartsAtLogin(bool shouldStartAtLogin) async {
    try {
      final isRunningOnLinux = host.platform == HostPlatformEnum.linux;
      final autostartFile = datasource.autostartFile;

      if (isRunningOnLinux == false || autostartFile == null) {
        return const Result.success();
      }

      if (shouldStartAtLogin) {
        await datasource.writeAutostartFile(autostartFile);

        return const Result.success();
      }

      await datasource.deleteAutostartFile(autostartFile);

      return const Result.success();
    } catch (error, stackTrace) {
      return Result.failureFromCatch(error, stackTrace);
    }
  }
}
