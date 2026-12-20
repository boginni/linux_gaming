import 'package:platform_io/platform_io.dart';

import '../dto/models/apk_info_model.dart';
import '../readers/apk_info_reader.dart';

class ApkInfoDatasource {
  const ApkInfoDatasource(this.files, this.background);

  final FileSystemDatasource files;
  final BackgroundWorkDatasource background;

  Future<ApkInfoModel?> readApkInfo(String apkPath) async {
    final apkBytes = await files.readBytes(apkPath);

    return background.run(() => ApkInfoReader(apkBytes).read());
  }
}
