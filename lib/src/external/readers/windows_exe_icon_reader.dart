import 'dart:typed_data';

import '../dto/models/icon_file_model.dart';

/// A reader of a Windows program's main icon, for [readMainIcon].
///
/// QUIRK: the layout is the PE format's `.rsrc` section, described at
/// https://learn.microsoft.com/windows/win32/debug/pe-format. The first
/// `RT_GROUP_ICON` is the one Windows shows; its largest image is kept, as a
/// PNG when it is one, else wrapped in a one-image `.ico`.
class WindowsExeIconReader {
  const WindowsExeIconReader(
    this.bytes, {
    this.iconResourceType = 3,
    this.iconGroupResourceType = 14,
  });

  final Uint8List bytes;
  final int iconResourceType;
  final int iconGroupResourceType;

  Uint8List? readMainIcon() {
    final isDosProgram = _hasBytesAt(0, 64) && bytes[0] == 0x4D;
    final hasDosSignature = isDosProgram && bytes[1] == 0x5A;

    if (hasDosSignature == false) {
      return null;
    }

    final peHeader = _readUint32At(0x3C);
    final hasPeSignature =
        _hasBytesAt(peHeader, 24) && _readUint32At(peHeader) == 0x00004550;

    if (hasPeSignature == false) {
      return null;
    }

    final sectionCount = _readUint16At(peHeader + 6);
    final optionalHeaderSize = _readUint16At(peHeader + 20);
    final optionalHeader = peHeader + 24;
    final is64BitProgram = _readUint16At(optionalHeader) == 0x20b;
    final dataDirectories = optionalHeader + (is64BitProgram ? 112 : 96);
    final resourceDirectoryEntry = dataDirectories + 16;

    if (_hasBytesAt(resourceDirectoryEntry, 8) == false) {
      return null;
    }

    final resourceAddress = _readUint32At(resourceDirectoryEntry);
    final sectionTable = optionalHeader + optionalHeaderSize;
    final resourceRoot = _fileOffsetOf(
      resourceAddress,
      sectionTable: sectionTable,
      sectionCount: sectionCount,
    );

    if (resourceAddress == 0 || resourceRoot == null) {
      return null;
    }

    final groupData = _readResource(
      resourceRoot,
      type: iconGroupResourceType,
      sectionTable: sectionTable,
      sectionCount: sectionCount,
    );

    if (groupData == null || groupData.length < 6) {
      return null;
    }

    final group = ByteData.sublistView(groupData);
    final imageCount = group.getUint16(4, Endian.little);
    var bestEntry = -1;
    var bestScore = -1;

    for (var index = 0; index < imageCount; index++) {
      final groupEntry = 6 + index * 14;

      if (groupEntry + 14 > groupData.length) {
        break;
      }

      final widthByte = groupData[groupEntry];
      final width = widthByte == 0 ? 256 : widthByte;
      final bitCount = group.getUint16(groupEntry + 6, Endian.little);
      final score = width * 100 + bitCount;

      if (score > bestScore) {
        bestScore = score;
        bestEntry = groupEntry;
      }
    }

    if (bestEntry < 0) {
      return null;
    }

    final imageData = _readResource(
      resourceRoot,
      type: iconResourceType,
      id: group.getUint16(bestEntry + 12, Endian.little),
      sectionTable: sectionTable,
      sectionCount: sectionCount,
    );

    if (imageData == null) {
      return null;
    }

    final isPng = imageData.length > 4 && imageData[0] == 0x89;
    final hasPngSignature = isPng && imageData[1] == 0x50;

    if (hasPngSignature) {
      return imageData;
    }

    return IconFileModel(
      groupEntry: Uint8List.sublistView(groupData, bestEntry, bestEntry + 14),
      imageData: imageData,
    ).toBytes();
  }

  /// Returns the resource of [type] with [id], or the first.
  Uint8List? _readResource(
    int resourceRoot, {
    required int type,
    required int sectionTable,
    required int sectionCount,
    int? id,
  }) {
    final typeFolder = _findChildFolder(resourceRoot, resourceRoot, id: type);
    final nameFolder = typeFolder == null
        ? null
        : _findChildFolder(resourceRoot, typeFolder, id: id);
    final languageFolder = nameFolder == null
        ? null
        : _firstChildTarget(nameFolder);

    if (languageFolder == null || languageFolder >= 0x80000000) {
      return null;
    }

    final dataEntry = resourceRoot + languageFolder;

    if (_hasBytesAt(dataEntry, 8) == false) {
      return null;
    }

    final dataOffset = _fileOffsetOf(
      _readUint32At(dataEntry),
      sectionTable: sectionTable,
      sectionCount: sectionCount,
    );
    final dataSize = _readUint32At(dataEntry + 4);

    if (dataOffset == null) {
      return null;
    }

    if (_hasBytesAt(dataOffset, dataSize) == false) {
      return null;
    }

    return Uint8List.sublistView(bytes, dataOffset, dataOffset + dataSize);
  }

  /// Returns the folder [folder] holds with [id], or its first folder.
  int? _findChildFolder(int resourceRoot, int folder, {int? id}) {
    if (_hasBytesAt(folder, 16) == false) {
      return null;
    }

    final entryCount = _readUint16At(folder + 12) + _readUint16At(folder + 14);

    for (var index = 0; index < entryCount; index++) {
      final folderEntry = folder + 16 + index * 8;

      if (_hasBytesAt(folderEntry, 8) == false) {
        return null;
      }

      final nameOrId = _readUint32At(folderEntry);
      final target = _readUint32At(folderEntry + 4);
      final isWantedEntry = id == null || nameOrId == id;
      final isFolder = target >= 0x80000000;

      if (isWantedEntry && isFolder) {
        return resourceRoot + (target & 0x7FFFFFFF);
      }
    }

    return null;
  }

  int? _firstChildTarget(int folder) {
    final hasFirstEntry = _hasBytesAt(folder, 24);
    final entryCount = hasFirstEntry
        ? _readUint16At(folder + 12) + _readUint16At(folder + 14)
        : 0;

    if (entryCount == 0) {
      return null;
    }

    return _readUint32At(folder + 20);
  }

  int? _fileOffsetOf(
    int address, {
    required int sectionTable,
    required int sectionCount,
  }) {
    for (var index = 0; index < sectionCount; index++) {
      final section = sectionTable + index * 40;

      if (_hasBytesAt(section, 40) == false) {
        return null;
      }

      final virtualSize = _readUint32At(section + 8);
      final virtualAddress = _readUint32At(section + 12);
      final rawSize = _readUint32At(section + 16);
      final rawPointer = _readUint32At(section + 20);
      final sectionSize = virtualSize > rawSize ? virtualSize : rawSize;
      final sectionEnd = virtualAddress + sectionSize;
      final isInSection = address >= virtualAddress && address < sectionEnd;

      if (isInSection) {
        return address - virtualAddress + rawPointer;
      }
    }

    return null;
  }

  bool _hasBytesAt(int offset, int length) =>
      offset >= 0 && offset + length <= bytes.length;

  int _readUint16At(int offset) => ByteData.sublistView(
    bytes,
    offset,
    offset + 2,
  ).getUint16(0, Endian.little);

  int _readUint32At(int offset) => ByteData.sublistView(
    bytes,
    offset,
    offset + 4,
  ).getUint32(0, Endian.little);
}
