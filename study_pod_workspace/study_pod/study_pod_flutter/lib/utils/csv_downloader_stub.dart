/// Non-web fallback: triggers clipboard copy in the caller instead of a DOM download.
Future<bool> downloadCsvFile({
  required String filename,
  required String csvContent,
}) async => false;
