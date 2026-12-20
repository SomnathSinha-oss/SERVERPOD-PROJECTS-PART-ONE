import 'dart:typed_data';

/// Non-web fallback no-op for browser file downloads.
Future<void> triggerBrowserDownload({
  required Uint8List bytes,
  required String filename,
  required String mimeType,
}) async {
  // No-op on non-web platforms (VM tests, desktop stubs).
}
