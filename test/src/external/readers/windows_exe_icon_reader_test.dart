import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:linux_gaming/src/external/readers/windows_exe_icon_reader.dart';

/// Builds a 32-bit Windows program holding one icon group with [iconImage].
Uint8List windowsProgramWith(Uint8List iconImage) {
  const peHeader = 0x80;
  const optionalHeader = peHeader + 24;
  const optionalHeaderSize = 0xE0;
  const sectionTable = optionalHeader + optionalHeaderSize;
  const resourceRoot = 0x200;
  const resourceAddress = 0x1000;
  const sectionSize = 0x400;

  final program = ByteData(resourceRoot + sectionSize);

  void folder(int offset, List<List<int>> idsAndTargets) {
    program.setUint16(offset + 14, idsAndTargets.length, Endian.little);

    for (final (index, idAndTarget) in idsAndTargets.indexed) {
      final folderEntry = offset + 16 + index * 8;

      program
        ..setUint32(folderEntry, idAndTarget[0], Endian.little)
        ..setUint32(folderEntry + 4, idAndTarget[1], Endian.little);
    }
  }

  void dataEntry(int offset, int dataOffset, int dataSize) {
    program
      ..setUint32(offset, resourceAddress + dataOffset, Endian.little)
      ..setUint32(offset + 4, dataSize, Endian.little);
  }

  program
    ..setUint8(0, 0x4D)
    ..setUint8(1, 0x5A)
    ..setUint32(0x3C, peHeader, Endian.little)
    ..setUint32(peHeader, 0x00004550, Endian.little)
    ..setUint16(peHeader + 6, 1, Endian.little)
    ..setUint16(peHeader + 20, optionalHeaderSize, Endian.little)
    ..setUint16(optionalHeader, 0x10b, Endian.little)
    ..setUint32(optionalHeader + 96 + 16, resourceAddress, Endian.little)
    ..setUint32(sectionTable + 8, sectionSize, Endian.little)
    ..setUint32(sectionTable + 12, resourceAddress, Endian.little)
    ..setUint32(sectionTable + 16, sectionSize, Endian.little)
    ..setUint32(sectionTable + 20, resourceRoot, Endian.little);

  const subfolder = 0x80000000;

  folder(resourceRoot, [
    [3, subfolder | 0x020],
    [14, subfolder | 0x080],
  ]);
  folder(resourceRoot + 0x020, [
    [1, subfolder | 0x040],
  ]);
  folder(resourceRoot + 0x040, [
    [0x409, 0x060],
  ]);
  dataEntry(resourceRoot + 0x060, 0x200, iconImage.length);
  folder(resourceRoot + 0x080, [
    [1, subfolder | 0x0A0],
  ]);
  folder(resourceRoot + 0x0A0, [
    [0x409, 0x0C0],
  ]);
  dataEntry(resourceRoot + 0x0C0, 0x100, 20);

  const iconGroup = resourceRoot + 0x100;

  program
    ..setUint16(iconGroup + 2, 1, Endian.little)
    ..setUint16(iconGroup + 4, 1, Endian.little)
    ..setUint8(iconGroup + 6, 32)
    ..setUint8(iconGroup + 7, 32)
    ..setUint16(iconGroup + 6 + 4, 1, Endian.little)
    ..setUint16(iconGroup + 6 + 6, 32, Endian.little)
    ..setUint32(iconGroup + 6 + 8, iconImage.length, Endian.little)
    ..setUint16(iconGroup + 6 + 12, 1, Endian.little);

  final programBytes = program.buffer.asUint8List()
    ..setAll(resourceRoot + 0x200, iconImage);

  return programBytes;
}

void main() {
  test('given a file that is not a Windows program then it has no icon', () {
    final notAProgram = Uint8List.fromList(List.filled(128, 7));

    expect(WindowsExeIconReader(notAProgram).readMainIcon(), isNull);
  });

  test('given a cut-off Windows program then it has no icon', () {
    final cutProgram = windowsProgramWith(Uint8List(16)).sublist(0, 0x150);

    expect(WindowsExeIconReader(cutProgram).readMainIcon(), isNull);
  });

  test('given an icon stored as PNG then the PNG comes back as is', () {
    final pngImage = Uint8List.fromList([0x89, 0x50, 0x4E, 0x47, 1, 2, 3, 4]);

    final icon = WindowsExeIconReader(
      windowsProgramWith(pngImage),
    ).readMainIcon();

    expect(icon, pngImage);
  });

  test('given an icon stored as a bitmap then it is wrapped as an .ico', () {
    final bitmapImage = Uint8List.fromList(List.filled(40, 9));

    final icon = WindowsExeIconReader(
      windowsProgramWith(bitmapImage),
    ).readMainIcon()!;
    final iconFile = ByteData.sublistView(icon);

    expect(iconFile.getUint16(2, Endian.little), 1);
    expect(iconFile.getUint16(4, Endian.little), 1);
    expect(icon[6], 32);
    expect(iconFile.getUint32(14, Endian.little), bitmapImage.length);
    expect(icon.sublist(22), bitmapImage);
  });
}
