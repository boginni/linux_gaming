import 'package:platform_io/platform_io.dart';

class FileManagerDatasource {
  const FileManagerDatasource(this.processes, this.files);

  final ProcessDatasource processes;
  final FileSystemDatasource files;

  /// Opens the file manager on [path], selected inside its folder.
  ///
  /// QUIRK: the freedesktop `FileManager1.ShowItems` call selects the item;
  /// file managers without it get the folder through `xdg-open`.
  Future<void> showInFiles(String path) async {
    final shownPath = _nearestExistingPath(path);
    final showItemsResult = await processes.run('dbus-send', [
      '--session',
      '--print-reply',
      '--dest=org.freedesktop.FileManager1',
      '/org/freedesktop/FileManager1',
      'org.freedesktop.FileManager1.ShowItems',
      'array:string:${Uri.file(shownPath)}',
      'string:',
    ]);

    if (showItemsResult.exitCode == 0) {
      return;
    }

    final folder = files.folderExists(shownPath)
        ? shownPath
        : files.parentOf(shownPath);
    final openResult = await processes.run('xdg-open', [folder]);

    if (openResult.exitCode != 0) {
      throw LocalProcessException(
        'xdg-open',
        [folder],
        openResult.stderr,
        openResult.exitCode,
      );
    }
  }

  Future<void> openLink(String url) async {
    final openResult = await processes.run('xdg-open', [url]);

    if (openResult.exitCode != 0) {
      throw LocalProcessException(
        'xdg-open',
        [url],
        openResult.stderr,
        openResult.exitCode,
      );
    }
  }

  String _nearestExistingPath(String path) {
    var existingPath = path;

    while (_isMissingBelowRoot(existingPath)) {
      existingPath = files.parentOf(existingPath);
    }

    return existingPath;
  }

  bool _isMissingBelowRoot(String path) {
    final isMissing =
        files.fileExists(path) == false && files.folderExists(path) == false;
    final isRoot = files.parentOf(path) == path;

    return isMissing && isRoot == false;
  }
}
