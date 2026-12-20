import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:linux_gaming/src/external/readers/apk_info_reader.dart';

/// Encodes [elements] as Android binary XML with a UTF-16 string pool.
Uint8List binaryXmlOf(List<(String, Map<String, Object>)> elements) {
  final strings = <String>[];

  int indexOf(String text) {
    final existingIndex = strings.indexOf(text);

    if (existingIndex >= 0) {
      return existingIndex;
    }

    strings.add(text);

    return strings.length - 1;
  }

  final elementChunks = <Uint8List>[];

  for (final (elementName, attributes) in elements) {
    final chunk = ByteData(16 + 20 + attributes.length * 20)
      ..setUint16(0, 0x0102, Endian.little)
      ..setUint16(2, 16, Endian.little)
      ..setUint32(4, 16 + 20 + attributes.length * 20, Endian.little)
      ..setUint32(16, 0xFFFFFFFF, Endian.little)
      ..setUint32(20, indexOf(elementName), Endian.little)
      ..setUint16(24, 20, Endian.little)
      ..setUint16(26, 20, Endian.little)
      ..setUint16(28, attributes.length, Endian.little);

    for (final (index, attributeName) in attributes.keys.indexed) {
      final attribute = 36 + index * 20;
      final attributeValue = attributes[attributeName];

      chunk
        ..setUint32(attribute, 0xFFFFFFFF, Endian.little)
        ..setUint32(attribute + 4, indexOf(attributeName), Endian.little)
        ..setUint16(attribute + 12, 8, Endian.little);

      if (attributeValue is int) {
        chunk
          ..setUint32(attribute + 8, 0xFFFFFFFF, Endian.little)
          ..setUint8(attribute + 15, 0x10)
          ..setUint32(attribute + 16, attributeValue, Endian.little);
      }

      if (attributeValue is String) {
        final valueIndex = indexOf(attributeValue);

        chunk
          ..setUint32(attribute + 8, valueIndex, Endian.little)
          ..setUint8(attribute + 15, 0x03)
          ..setUint32(attribute + 16, valueIndex, Endian.little);
      }
    }

    elementChunks.add(chunk.buffer.asUint8List());
  }

  final stringBytes = BytesBuilder();
  final stringOffsets = <int>[];

  for (final text in strings) {
    stringOffsets.add(stringBytes.length);

    final encodedText = ByteData(2 + text.length * 2 + 2)
      ..setUint16(0, text.length, Endian.little);

    for (final (index, codeUnit) in text.codeUnits.indexed) {
      encodedText.setUint16(2 + index * 2, codeUnit, Endian.little);
    }

    stringBytes.add(encodedText.buffer.asUint8List());
  }

  final stringsStart = 28 + strings.length * 4;
  final poolSize = stringsStart + stringBytes.length;
  final pool = ByteData(stringsStart)
    ..setUint16(0, 0x0001, Endian.little)
    ..setUint16(2, 28, Endian.little)
    ..setUint32(4, poolSize, Endian.little)
    ..setUint32(8, strings.length, Endian.little)
    ..setUint32(20, stringsStart, Endian.little);

  for (final (index, offset) in stringOffsets.indexed) {
    pool.setUint32(28 + index * 4, offset, Endian.little);
  }

  final body =
      (BytesBuilder()
            ..add(pool.buffer.asUint8List())
            ..add(stringBytes.takeBytes())
            ..add([for (final chunk in elementChunks) ...chunk]))
          .takeBytes();
  final header = ByteData(8)
    ..setUint16(0, 0x0003, Endian.little)
    ..setUint16(2, 8, Endian.little)
    ..setUint32(4, 8 + body.length, Endian.little);

  return (BytesBuilder()
        ..add(header.buffer.asUint8List())
        ..add(body))
      .takeBytes();
}

Uint8List apkWith({
  required Uint8List manifest,
  List<String> libraryFiles = const [],
}) {
  final apk = Archive()
    ..add(ArchiveFile.bytes('AndroidManifest.xml', manifest));

  for (final libraryFile in libraryFiles) {
    apk.add(ArchiveFile.bytes(libraryFile, Uint8List(4)));
  }

  return ZipEncoder().encodeBytes(apk);
}

void main() {
  test(
    'given an APK when reading it then its package, version and SDKs come back',
    () {
      final apkInfo = ApkInfoReader(
        apkWith(
          manifest: binaryXmlOf([
            ('manifest', {'package': 'com.puzzle', 'versionName': '2.1'}),
            ('uses-sdk', {'minSdkVersion': 23, 'targetSdkVersion': 35}),
            ('application', {}),
          ]),
          libraryFiles: [
            'lib/arm64-v8a/libgame.so',
            'lib/arm64-v8a/libsound.so',
            'lib/x86_64/libgame.so',
          ],
        ),
      ).read()!;

      expect(apkInfo.packageName, 'com.puzzle');
      expect(apkInfo.versionName, '2.1');
      expect(apkInfo.minSdk, 23);
      expect(apkInfo.targetSdk, 35);
      expect(apkInfo.abis, unorderedEquals(['arm64-v8a', 'x86_64']));
      expect(apkInfo.usesPlayServices, isFalse);
    },
  );

  test(
    'given an APK naming Play Services when reading it then it uses them',
    () {
      final apkInfo = ApkInfoReader(
        apkWith(
          manifest: binaryXmlOf([
            ('manifest', {'package': 'com.puzzle'}),
            ('meta-data', {'name': 'com.google.android.gms.version'}),
          ]),
        ),
      ).read()!;

      expect(apkInfo.usesPlayServices, isTrue);
      expect(apkInfo.abis, isEmpty);
    },
  );

  test('given a zip with no manifest then it is not an APK', () {
    final notAnApk = ZipEncoder().encodeBytes(
      Archive()..add(ArchiveFile.bytes('readme.txt', Uint8List(3))),
    );

    expect(ApkInfoReader(notAnApk).read(), isNull);
  });
}
