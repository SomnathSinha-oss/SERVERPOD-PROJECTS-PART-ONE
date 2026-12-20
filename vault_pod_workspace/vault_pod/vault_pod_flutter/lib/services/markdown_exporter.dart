import 'markdown_exporter_stub.dart'
    if (dart.library.js_interop) 'markdown_exporter_web.dart'
    as impl;

/// Converts a note title into a safe `.md` filename (preserving letters,
/// numbers, underscores, and hyphens).
String sanitizeMarkdownFileName(String title) {
  final cleaned = title
      .trim()
      .replaceAll(RegExp(r'[^a-zA-Z0-9 _-]+'), '')
      .replaceAll(RegExp(r'\s+'), '_')
      .replaceAll(RegExp(r'_+'), '_')
      .replaceAll(RegExp(r'^_+|_+$'), '');
  final stem = cleaned.isEmpty ? 'untitled-note' : cleaned;
  return '$stem.md';
}

/// Triggers a local `.md` file download on Flutter Web via `package:web`.
///
/// Returns `true` when the browser download was triggered, or `false` on
/// non-web platforms where anchor downloads are unavailable.
bool exportMarkdownFile({
  required String title,
  required String content,
}) {
  return impl.downloadMarkdownFile(
    fileName: sanitizeMarkdownFileName(title),
    content: content,
  );
}
