import 'dart:typed_data';

/// An `.ico` file holding one image of a Windows program, as [toBytes].
///
/// QUIRK: [groupEntry] is the image's 14-byte entry in the icon group; the
/// `.ico` header holds the same fields, with the data's offset instead of id.
class IconFileModel {
  const IconFileModel({required this.groupEntry, required this.imageData});

  final Uint8List groupEntry;
  final Uint8List imageData;

  Uint8List toBytes() {
    const headerSize = 22;
    final groupEntryFields = ByteData.sublistView(groupEntry);
    final iconFileHeader = ByteData(headerSize)
      ..setUint16(2, 1, Endian.little)
      ..setUint16(4, 1, Endian.little)
      ..setUint8(6, groupEntry[0])
      ..setUint8(7, groupEntry[1])
      ..setUint8(8, groupEntry[2])
      ..setUint16(
        10,
        groupEntryFields.getUint16(4, Endian.little),
        Endian.little,
      )
      ..setUint16(
        12,
        groupEntryFields.getUint16(6, Endian.little),
        Endian.little,
      )
      ..setUint32(14, imageData.length, Endian.little)
      ..setUint32(18, headerSize, Endian.little);

    return (BytesBuilder(copy: false)
          ..add(iconFileHeader.buffer.asUint8List())
          ..add(imageData))
        .takeBytes();
  }
}
