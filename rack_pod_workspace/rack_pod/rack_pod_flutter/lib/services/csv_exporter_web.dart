import 'dart:convert';
import 'dart:js_interop';

import 'package:web/web.dart' as web;

/// Triggers a UTF-8 BOM CSV file download in Chrome / Flutter Web.
Future<bool> triggerCsvDownload(String csvContent, String filename) async {
  final contentWithBom = csvContent.startsWith('\uFEFF')
      ? csvContent
      : '\uFEFF$csvContent';
  final bytes = utf8.encode(contentWithBom);
  final blob = web.Blob(
    [bytes.toJS].toJS,
    web.BlobPropertyBag(type: 'text/csv;charset=utf-8'),
  );
  final url = web.URL.createObjectURL(blob);
  final anchor = web.HTMLAnchorElement()
    ..href = url
    ..download = filename
    ..style.display = 'none';

  web.document.body?.appendChild(anchor);
  anchor.click();
  anchor.remove();
  web.URL.revokeObjectURL(url);
  return true;
}
