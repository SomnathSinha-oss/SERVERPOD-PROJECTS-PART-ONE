import 'dart:convert';
import 'dart:js_interop';
import 'dart:typed_data';

import 'package:web/web.dart' as web;

/// Downloads [csvContent] as a UTF-8 CSV file (preserving any leading `\uFEFF`
/// BOM) using `package:web` Blob + object URL + anchor click.
Future<bool> downloadCsvFile({
  required String filename,
  required String csvContent,
}) async {
  final bytes = Uint8List.fromList(utf8.encode(csvContent));
  final blob = web.Blob(
    <JSAny>[bytes.toJS].toJS,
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
