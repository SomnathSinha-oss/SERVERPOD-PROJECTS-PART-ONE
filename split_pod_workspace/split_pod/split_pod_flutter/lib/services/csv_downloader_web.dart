import 'dart:js_interop';

import 'package:web/web.dart' as web;

/// Downloads [content] as a UTF-8 CSV file (with BOM for Excel compatibility
/// with symbols such as `₹`, dashes, and bullets) via Blob + Object URL.
bool triggerCsvDownload({
  required String filename,
  required String content,
}) {
  // Prepend UTF-8 BOM (\uFEFF) so Microsoft Excel on Windows detects UTF-8.
  final bomContent = content.startsWith('\uFEFF') ? content : '\uFEFF$content';
  final parts = <web.BlobPart>[bomContent.toJS].toJS;
  final blob = web.Blob(
    parts,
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
