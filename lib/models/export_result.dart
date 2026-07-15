class ExportResult {
  final String filePath;
  final String fileName;
  final String mimeType;
  final int recordCount;

  ExportResult({
    required this.filePath,
    required this.fileName,
    required this.mimeType,
    required this.recordCount,
  });
}
