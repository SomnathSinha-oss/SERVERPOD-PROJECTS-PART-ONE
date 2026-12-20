import 'dart:js_interop';

import 'package:web/web.dart' as web;

/// Downloads [content] as a UTF-8 CSV file in Flutter Web using `package:web`.
Future<bool> triggerCsvDownload({
  required String filename,
  required String content,
}) async {
  final bomContent = content.startsWith('\uFEFF') ? content : '\uFEFF$content';
  final blob = web.Blob(
    <JSAny>[bomContent.toJS].toJS,
    web.BlobPropertyBag(type: 'text/csv;charset=utf-8'),
  );
  final objectUrl = web.URL.createObjectURL(blob);
  final anchor = web.HTMLAnchorElement()
    ..href = objectUrl
    ..download = filename
    ..style.display = 'none';
  web.document.body?.append(anchor);
  anchor.click();
  anchor.remove();
  web.URL.revokeObjectURL(objectUrl);
  return true;
}
