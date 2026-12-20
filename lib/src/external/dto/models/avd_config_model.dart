class AvdConfigModel {
  const AvdConfigModel(this.valuesByKey);

  factory AvdConfigModel.fromText(String configText) {
    final valuesByKey = <String, String>{};

    for (final line in configText.split('\n')) {
      final separatorIndex = line.indexOf('=');

      if (separatorIndex > 0) {
        valuesByKey[line.substring(0, separatorIndex).trim()] = line
            .substring(separatorIndex + 1)
            .trim();
      }
    }

    return AvdConfigModel(valuesByKey);
  }

  final Map<String, String> valuesByKey;

  String? valueOf(String configKey) => valuesByKey[configKey];

  int? get apiLevel {
    final targetPattern = RegExp(r'android-(\d+)');
    final target = valueOf('target') ?? valueOf('image.sysdir.1') ?? '';

    return int.tryParse(targetPattern.firstMatch(target)?.group(1) ?? '');
  }
}
