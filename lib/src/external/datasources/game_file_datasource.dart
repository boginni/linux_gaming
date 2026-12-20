import 'package:feature_file_picker/feature_file_picker.dart';
import 'package:platform_io/platform_io.dart';

class GameFileDatasource {
  const GameFileDatasource(
    this.picker,
    this.files, {
    this.gameExtensions = const ['exe', 'EXE', 'apk', 'APK'],
    this.imageExtensions = const ['png', 'PNG', 'jpg', 'jpeg', 'ico', 'webp'],
  });

  final FilePicker picker;
  final FileSystemDatasource files;
  final List<String> gameExtensions;
  final List<String> imageExtensions;

  Future<String?> pickGamePath({required String typeLabel}) async {
    final pickedFile = await picker.pickFile(
      types: [
        FileTypeGroupEntity(label: typeLabel, extensions: gameExtensions),
      ],
    );

    return pickedFile?.path;
  }

  Future<String?> pickImagePath({required String typeLabel}) async {
    final pickedFile = await picker.pickFile(
      types: [
        FileTypeGroupEntity(label: typeLabel, extensions: imageExtensions),
      ],
    );

    return pickedFile?.path;
  }

  Future<String?> pickFolder() => picker.pickDirectory();

  bool fileExists(String path) => files.fileExists(path);

  int byteCountOf(String path) => files.stat(path)?.size ?? 0;
}
