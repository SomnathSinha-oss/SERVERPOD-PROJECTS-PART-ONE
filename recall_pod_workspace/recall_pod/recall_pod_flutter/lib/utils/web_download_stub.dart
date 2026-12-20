/// Fallback stub when not running in a browser JS interop environment.
void downloadJsonFile({
  required String filename,
  required String jsonContent,
}) {
  throw UnsupportedError(
    'Browser JSON download is only supported on Flutter Web.',
  );
}
