import 'dart:async';
import 'dart:js_interop';

import 'package:web/web.dart' as web;

import 'web_file_helper.dart';

Future<PickedCsvFile?> pickLocalCsvFile() {
  final completer = Completer<PickedCsvFile?>();
  final input = web.HTMLInputElement()
    ..type = 'file'
    ..accept = '.csv,text/csv';

  input.addEventListener(
    'change',
    ((web.Event _) {
      final files = input.files;
      if (files == null || files.length == 0) {
        if (!completer.isCompleted) completer.complete(null);
        return;
      }
      final file = files.item(0);
      if (file == null) {
        if (!completer.isCompleted) completer.complete(null);
        return;
      }
      final reader = web.FileReader();
      reader.addEventListener(
        'load',
        ((web.Event _) {
          final text = (reader.result as JSString?)?.toDart ?? '';
          if (!completer.isCompleted) {
            completer.complete(
              PickedCsvFile(fileName: file.name, content: text),
            );
          }
        }).toJS,
      );
      reader.addEventListener(
        'error',
        ((web.Event _) {
          if (!completer.isCompleted) completer.complete(null);
        }).toJS,
      );
      reader.readAsText(file);
    }).toJS,
  );

  input.addEventListener(
    'cancel',
    ((web.Event _) {
      if (!completer.isCompleted) completer.complete(null);
    }).toJS,
  );

  input.click();
  return completer.future;
}

Future<bool> downloadCsvFile({
  required String fileName,
  required String content,
}) async {
  final payload = content.startsWith('\uFEFF') ? content : '\uFEFF$content';
  final parts = <JSString>[payload.toJS].toJS;
  final blob = web.Blob(
    parts,
    web.BlobPropertyBag(type: 'text/csv;charset=utf-8'),
  );
  final url = web.URL.createObjectURL(blob);
  final anchor = web.HTMLAnchorElement()
    ..href = url
    ..download = fileName;
  anchor.click();
  web.URL.revokeObjectURL(url);
  return true;
}
