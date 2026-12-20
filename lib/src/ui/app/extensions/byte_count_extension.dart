extension ByteCountExtension on int {
  String get readableByteCount {
    const units = ['B', 'KB', 'MB', 'GB', 'TB'];
    var amount = toDouble();
    var unitIndex = 0;

    final lastUnitIndex = units.length - 1;

    while (amount >= 1024 && unitIndex < lastUnitIndex) {
      amount /= 1024;
      unitIndex++;
    }

    final decimals = unitIndex == 0 ? 0 : 1;

    return '${amount.toStringAsFixed(decimals)} ${units[unitIndex]}';
  }
}
