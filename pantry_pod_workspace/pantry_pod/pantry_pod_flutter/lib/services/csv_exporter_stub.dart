/// Non-web stub for CSV file downloads (returns `false` so callers can fall
/// back to clipboard copy in tests or non-browser environments).
Future<bool> triggerCsvDownload({
  required String filename,
  required String content,
}) async => false;
