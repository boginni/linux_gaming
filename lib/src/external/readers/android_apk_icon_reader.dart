import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:path/path.dart' as p;

/// A reader of an Android app's launcher icon, for [readLauncherIcon].
///
/// QUIRK: the real icon is named in the binary manifest; this guesses it from
/// the usual `ic_launcher` names, so an app with renamed resources has none.
class AndroidApkIconReader {
  const AndroidApkIconReader(
    this.bytes, {
    this.densities = const ['xxxhdpi', 'xxhdpi', 'xhdpi', 'hdpi', 'mdpi'],
    this.skippedLayers = const ['foreground', 'background', 'monochrome'],
  });

  final Uint8List bytes;
  final List<String> densities;
  final List<String> skippedLayers;

  Uint8List? readLauncherIcon() {
    final apk = ZipDecoder().decodeBytes(bytes);
    ArchiveFile? bestIcon;
    var bestRank = densities.length * 2;

    for (final file in apk.files) {
      final fileName = p.basename(file.name);
      final isLauncherPng =
          fileName.startsWith('ic_launcher') && fileName.endsWith('.png');
      final isLayer = skippedLayers.any(fileName.contains);
      final densityIndex = densities.indexWhere(file.name.contains);
      final isUsable = isLauncherPng && isLayer == false;

      if (isUsable == false || densityIndex < 0) {
        continue;
      }

      final isRoundVariant = fileName.contains('round');
      final rank = densityIndex * 2 + (isRoundVariant ? 1 : 0);

      if (rank < bestRank) {
        bestRank = rank;
        bestIcon = file;
      }
    }

    return bestIcon?.readBytes();
  }
}
