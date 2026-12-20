import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:platform_io/platform_io.dart';

import '../../domain/repositories/desktop_repository.dart';
import '../datasources/clipboard_datasource.dart';
import '../datasources/file_manager_datasource.dart';

class DesktopRepositoryImpl implements DesktopRepository {
  const DesktopRepositoryImpl(
    this.fileManagerDatasource,
    this.clipboardDatasource,
    this.host,
  );

  final FileManagerDatasource fileManagerDatasource;
  final ClipboardDatasource clipboardDatasource;
  final HostPlatformDatasource host;

  @override
  Future<Result<void>> showInFiles(String path) async {
    try {
      final isRunningOnLinux = host.platform == HostPlatformEnum.linux;

      if (isRunningOnLinux == false) {
        return Result.failure(
          UnsupportedPlatformFailure('show in files', StackTrace.current),
        );
      }

      await fileManagerDatasource.showInFiles(path);

      return const Result.success();
    } catch (error, stackTrace) {
      return Result.failureFromCatch(error, stackTrace);
    }
  }

  @override
  Future<Result<void>> openLink(String url) async {
    try {
      final isRunningOnLinux = host.platform == HostPlatformEnum.linux;

      if (isRunningOnLinux == false) {
        return Result.failure(
          UnsupportedPlatformFailure('open link', StackTrace.current),
        );
      }

      await fileManagerDatasource.openLink(url);

      return const Result.success();
    } catch (error, stackTrace) {
      return Result.failureFromCatch(error, stackTrace);
    }
  }

  @override
  Future<Result<void>> copyText(String text) async {
    try {
      await clipboardDatasource.copyText(text);

      return const Result.success();
    } catch (error, stackTrace) {
      return Result.failureFromCatch(error, stackTrace);
    }
  }
}
