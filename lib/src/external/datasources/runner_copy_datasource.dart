import 'package:path/path.dart' as p;
import 'package:platform_io/platform_io.dart';

import '../../domain/failures/not_a_runner_copy_failure.dart';
import '../../domain/failures/runner_already_copied_failure.dart';
import 'app_folders_datasource.dart';

class RunnerCopyDatasource {
  const RunnerCopyDatasource(
    this.processes,
    this.files,
    this.appFolders, {
    this.partialCopySuffix = '.partial',
  });

  final ProcessDatasource processes;
  final FileSystemDatasource files;
  final AppFoldersDatasource appFolders;
  final String partialCopySuffix;

  String get appRunnersFolder => appFolders.runnersFolder;

  /// Copies [runnerFolder] into the app's runners folder, returning the copy.
  ///
  /// QUIRK: `platform_io` can't copy links, and a Proton build holds about
  /// 2000, so `cp -a` copies it. The copy is renamed only once whole.
  Future<String> copyRunner(String runnerFolder) async {
    final runnersFolder = appFolders.runnersFolder;
    final copiedFolder = files.join(runnersFolder, p.basename(runnerFolder));
    final partialFolder = '$copiedFolder$partialCopySuffix';

    if (files.folderExists(copiedFolder)) {
      throw RunnerAlreadyCopiedFailure(
        p.basename(runnerFolder),
        StackTrace.current,
      );
    }

    if (files.folderExists(partialFolder)) {
      await files.deleteFolder(partialFolder);
    }

    await files.createFolder(runnersFolder);

    final copyResult = await processes.run('cp', [
      '-a',
      '--',
      runnerFolder,
      partialFolder,
    ]);

    if (copyResult.exitCode != 0) {
      if (files.folderExists(partialFolder)) {
        await files.deleteFolder(partialFolder);
      }

      throw LocalProcessException(
        'cp',
        ['-a', '--', runnerFolder, partialFolder],
        copyResult.stderr,
        copyResult.exitCode,
      );
    }

    await files.rename(partialFolder, copiedFolder);

    return copiedFolder;
  }

  Future<void> deleteRunnerCopy(String runnerFolder) async {
    final isAppCopy = p.isWithin(appFolders.runnersFolder, runnerFolder);

    if (isAppCopy == false) {
      throw NotARunnerCopyFailure(runnerFolder, StackTrace.current);
    }

    await files.deleteFolder(runnerFolder);
  }
}
