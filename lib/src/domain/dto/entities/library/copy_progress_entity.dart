class CopyProgressEntity {
  const CopyProgressEntity({
    required this.copiedBytes,
    required this.totalBytes,
  });

  final int copiedBytes;
  final int totalBytes;

  double get share => totalBytes == 0 ? 1 : copiedBytes / totalBytes;
}
