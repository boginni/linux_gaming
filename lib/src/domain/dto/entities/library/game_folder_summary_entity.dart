class GameFolderSummaryEntity {
  const GameFolderSummaryEntity({
    required this.folder,
    required this.fileCount,
    required this.byteCount,
  });

  final String folder;
  final int fileCount;
  final int byteCount;
}
