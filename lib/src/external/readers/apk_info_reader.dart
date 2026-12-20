import 'dart:typed_data';

import 'package:archive/archive.dart';

import '../dto/models/apk_info_model.dart';
import '../dto/models/binary_xml_element_model.dart';
import 'android_binary_xml_reader.dart';

/// A reader of what [ApkInfoModel] holds, from an APK's manifest and libraries.
///
/// QUIRK: attribute ids are Android's `R.attr` values, for APKs whose
/// attribute names were stripped.
class ApkInfoReader {
  const ApkInfoReader(
    this.bytes, {
    this.minSdkVersionId = 0x0101020c,
    this.targetSdkVersionId = 0x01010270,
    this.nameId = 0x01010003,
    this.versionNameId = 0x0101021c,
    this.playServicesPrefix = 'com.google.android.gms',
  });

  final Uint8List bytes;
  final int minSdkVersionId;
  final int targetSdkVersionId;
  final int nameId;
  final int versionNameId;
  final String playServicesPrefix;

  ApkInfoModel? read() {
    final apk = ZipDecoder().decodeBytes(bytes);
    final manifestFile = apk.findFile('AndroidManifest.xml');

    if (manifestFile == null) {
      return null;
    }

    final elements = AndroidBinaryXmlReader(
      manifestFile.readBytes() ?? Uint8List(0),
    ).readElements();
    final manifest = elements.where((element) => element.name == 'manifest');
    final usesSdk = elements.where((element) => element.name == 'uses-sdk');
    final packageName = manifest.firstOrNull?.attribute('package');

    if (packageName is! String) {
      return null;
    }

    return ApkInfoModel(
      packageName: packageName,
      versionName: _textOf(
        manifest.firstOrNull?.attribute(
          'versionName',
          resourceId: versionNameId,
        ),
      ),
      minSdk: _sdkOf(
        usesSdk.firstOrNull?.attribute(
          'minSdkVersion',
          resourceId: minSdkVersionId,
        ),
      ),
      targetSdk: _sdkOf(
        usesSdk.firstOrNull?.attribute(
          'targetSdkVersion',
          resourceId: targetSdkVersionId,
        ),
      ),
      abis: _abisIn(apk),
      usesPlayServices: elements.any(_usesPlayServices),
    );
  }

  bool _usesPlayServices(BinaryXmlElementModel element) {
    final elementName = element.attribute('name', resourceId: nameId);

    return elementName is String && elementName.startsWith(playServicesPrefix);
  }

  List<String> _abisIn(Archive apk) {
    final libraryFolders = apk.files
        .map((file) => file.name.split('/'))
        .where((pathParts) => pathParts.length > 2 && pathParts.first == 'lib')
        .map((pathParts) => pathParts[1]);

    return libraryFolders.toSet().toList();
  }

  String? _textOf(Object? attributeValue) =>
      attributeValue is String ? attributeValue : null;

  int? _sdkOf(Object? attributeValue) => switch (attributeValue) {
    final int sdkNumber => sdkNumber,
    final String sdkText => int.tryParse(sdkText),
    _ => null,
  };
}
