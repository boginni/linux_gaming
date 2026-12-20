import 'dart:convert';
import 'dart:typed_data';

import '../dto/models/binary_xml_element_model.dart';

/// A reader of Android's binary XML into [BinaryXmlElementModel]s.
///
/// QUIRK: the format is AOSP's `ResourceTypes.h`: a string pool, a map from
/// attribute names to resource ids, then one chunk per element.
class AndroidBinaryXmlReader {
  const AndroidBinaryXmlReader(
    this.bytes, {
    this.stringPoolType = 0x0001,
    this.resourceMapType = 0x0180,
    this.startElementType = 0x0102,
    this.noIndex = 0xFFFFFFFF,
  });

  final Uint8List bytes;
  final int stringPoolType;
  final int resourceMapType;
  final int startElementType;
  final int noIndex;

  List<BinaryXmlElementModel> readElements() {
    final byteData = ByteData.sublistView(bytes);
    final elements = <BinaryXmlElementModel>[];
    var strings = const <String>[];
    var resourceIds = const <int>[];
    var chunk = byteData.getUint16(2, Endian.little);

    while (chunk + 8 <= bytes.length) {
      final chunkType = byteData.getUint16(chunk, Endian.little);
      final chunkSize = byteData.getUint32(chunk + 4, Endian.little);

      if (chunkSize < 8) {
        break;
      }

      if (chunkType == stringPoolType) {
        strings = _readStringPool(byteData, chunk);
      }

      if (chunkType == resourceMapType) {
        resourceIds = [
          for (var offset = chunk + 8; offset < chunk + chunkSize; offset += 4)
            byteData.getUint32(offset, Endian.little),
        ];
      }

      if (chunkType == startElementType) {
        elements.add(_readElement(byteData, chunk, strings, resourceIds));
      }

      chunk += chunkSize;
    }

    return elements;
  }

  BinaryXmlElementModel _readElement(
    ByteData byteData,
    int chunk,
    List<String> strings,
    List<int> resourceIds,
  ) {
    final headerSize = byteData.getUint16(chunk + 2, Endian.little);
    final element = chunk + headerSize;
    final nameIndex = byteData.getUint32(element + 4, Endian.little);
    final attributeStart = byteData.getUint16(element + 8, Endian.little);
    final attributeSize = byteData.getUint16(element + 10, Endian.little);
    final attributeCount = byteData.getUint16(element + 12, Endian.little);
    final attributesByName = <String, Object>{};

    for (var index = 0; index < attributeCount; index++) {
      final attribute = element + attributeStart + index * attributeSize;
      final attributeNameIndex = byteData.getUint32(
        attribute + 4,
        Endian.little,
      );
      final rawValueIndex = byteData.getUint32(attribute + 8, Endian.little);
      final valueType = byteData.getUint8(attribute + 15);
      final typedValue = byteData.getUint32(attribute + 16, Endian.little);
      final attributeName = _stringAt(strings, attributeNameIndex);
      final resourceId = attributeNameIndex < resourceIds.length
          ? resourceIds[attributeNameIndex]
          : null;
      final attributeValue = rawValueIndex == noIndex
          ? _typedValue(strings, valueType, typedValue)
          : _stringAt(strings, rawValueIndex);

      if (attributeValue == null) {
        continue;
      }

      attributesByName[attributeName] = attributeValue;

      if (resourceId != null) {
        attributesByName['@$resourceId'] = attributeValue;
      }
    }

    return BinaryXmlElementModel(
      name: _stringAt(strings, nameIndex),
      attributesByName: attributesByName,
    );
  }

  /// Returns a typed attribute's value: [int] for numbers, [String] for text.
  Object? _typedValue(List<String> strings, int valueType, int typedValue) {
    const stringType = 0x03;
    const decimalType = 0x10;
    const hexadecimalType = 0x11;
    const booleanType = 0x12;

    return switch (valueType) {
      stringType => _stringAt(strings, typedValue),
      decimalType || hexadecimalType || booleanType => typedValue,
      _ => null,
    };
  }

  String _stringAt(List<String> strings, int index) =>
      index < strings.length ? strings[index] : '';

  List<String> _readStringPool(ByteData byteData, int chunk) {
    const utf8Flag = 1 << 8;
    final stringCount = byteData.getUint32(chunk + 8, Endian.little);
    final flags = byteData.getUint32(chunk + 16, Endian.little);
    final stringsStart = chunk + byteData.getUint32(chunk + 20, Endian.little);
    final offsetsStart = chunk + byteData.getUint16(chunk + 2, Endian.little);
    final isUtf8 = flags & utf8Flag != 0;

    return [
      for (var index = 0; index < stringCount; index++)
        _readPoolString(
          byteData,
          stringsStart +
              byteData.getUint32(offsetsStart + index * 4, Endian.little),
          isUtf8: isUtf8,
        ),
    ];
  }

  String _readPoolString(
    ByteData byteData,
    int offset, {
    required bool isUtf8,
  }) {
    if (isUtf8) {
      final characterCountSize = byteData.getUint8(offset) & 0x80 == 0 ? 1 : 2;
      final byteCountStart = offset + characterCountSize;
      final byteCountHigh = byteData.getUint8(byteCountStart);
      final hasLongByteCount = byteCountHigh & 0x80 != 0;
      final byteCount = hasLongByteCount
          ? ((byteCountHigh & 0x7F) << 8) |
                byteData.getUint8(byteCountStart + 1)
          : byteCountHigh;
      final textStart = byteCountStart + (hasLongByteCount ? 2 : 1);

      return utf8.decode(
        bytes.sublist(textStart, textStart + byteCount),
        allowMalformed: true,
      );
    }

    final lengthHigh = byteData.getUint16(offset, Endian.little);
    final hasLongLength = lengthHigh & 0x8000 != 0;
    final length = hasLongLength
        ? ((lengthHigh & 0x7FFF) << 16) |
              byteData.getUint16(offset + 2, Endian.little)
        : lengthHigh;
    final textStart = offset + (hasLongLength ? 4 : 2);

    return String.fromCharCodes([
      for (var index = 0; index < length; index++)
        byteData.getUint16(textStart + index * 2, Endian.little),
    ]);
  }
}
