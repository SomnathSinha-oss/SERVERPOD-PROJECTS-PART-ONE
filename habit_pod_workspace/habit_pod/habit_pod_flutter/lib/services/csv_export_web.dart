import 'dart:js_interop';

import 'package:web/web.dart' as web;

/// Triggers a browser download of [content] with MIME type `text/csv;charset=utf-8`
/// using `package:web` and `dart:js_interop`.
Future<bool> downloadCsvFile({
  required String filename,
  required String content,
}) async {
  final blob = web.Blob(
    <JSAny>[content.toJS].toJS,
    web.BlobPropertyBag(type: 'text/csv;charset=utf-8'),
  );
  final url = web.URL.createObjectURL(blob);
  final anchor = web.HTMLAnchorElement()
    ..href = url
    ..download = filename
    ..style.display = 'none';
  web.document.body?.append(anchor);
  anchor.click();
  anchor.remove();
  web.URL.revokeObjectURL(url);
  return true;
}
