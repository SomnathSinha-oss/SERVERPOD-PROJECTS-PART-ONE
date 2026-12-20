import 'web_file_helper_stub.dart'
    if (dart.library.js_interop) 'web_file_helper_web.dart'
    as impl;

/// Result returned when picking a local CSV file in the browser.
class PickedCsvFile {
  const PickedCsvFile({
    required this.fileName,
    required this.content,
  });

  final String fileName;
  final String content;
}

/// Opens a browser file picker for `.csv` files (returns null if cancelled
/// or running on a non-web test harness).
Future<PickedCsvFile?> pickLocalCsvFile() => impl.pickLocalCsvFile();

/// Triggers a client-side CSV download in the browser.
Future<bool> downloadCsvFile({
  required String fileName,
  required String content,
}) => impl.downloadCsvFile(fileName: fileName, content: content);
