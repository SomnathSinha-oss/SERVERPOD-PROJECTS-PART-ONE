import 'dart:async';
import 'dart:js_interop';
import 'dart:math' as math;

import 'package:web/web.dart' as web;

/// Opens a browser file picker, scales the selected image down to at most
/// 1024px wide, compresses it as JPEG, and returns raw base64 bytes (no prefix)
/// suitable for storing offline inside SQLite / CRDT sync columns.
Future<String?> pickReceiptImageBase64({
  int maxDimension = 1024,
  double quality = 0.72,
}) {
  final completer = Completer<String?>();
  final input = web.HTMLInputElement()
    ..type = 'file'
    ..accept = 'image/*';

  var settled = false;
  void completeOnce(String? value) {
    if (!settled) {
      settled = true;
      completer.complete(value);
    }
  }

  input.addEventListener(
    'cancel',
    ((web.Event _) => completeOnce(null)).toJS,
  );

  input.addEventListener(
    'change',
    ((web.Event _) {
      final files = input.files;
      if (files == null || files.length == 0) {
        completeOnce(null);
        return;
      }
      final file = files.item(0);
      if (file == null) {
        completeOnce(null);
        return;
      }

      final reader = web.FileReader();
      reader.addEventListener(
        'error',
        ((web.Event _) => completeOnce(null)).toJS,
      );
      reader.addEventListener(
        'load',
        ((web.Event _) {
          final dataUrl = reader.result?.dartify();
          if (dataUrl is! String || !dataUrl.startsWith('data:')) {
            completeOnce(null);
            return;
          }
          _compressDataUrl(
            dataUrl,
            maxDimension,
            quality,
          ).then(completeOnce).catchError((_) => completeOnce(null));
        }).toJS,
      );
      reader.readAsDataURL(file);
    }).toJS,
  );

  input.click();
  return completer.future;
}

Future<String?> _compressDataUrl(
  String dataUrl,
  int maxDimension,
  double quality,
) {
  final completer = Completer<String?>();
  final image = web.HTMLImageElement();

  image.addEventListener(
    'error',
    ((web.Event _) => completer.complete(null)).toJS,
  );
  image.addEventListener(
    'load',
    ((web.Event _) {
      final naturalW = image.naturalWidth;
      final naturalH = image.naturalHeight;
      if (naturalW == 0 || naturalH == 0) {
        completer.complete(null);
        return;
      }

      final largest = math.max(naturalW, naturalH);
      final scale = largest > maxDimension ? maxDimension / largest : 1.0;
      final targetW = math.max(1, (naturalW * scale).round());
      final targetH = math.max(1, (naturalH * scale).round());

      final canvas = web.HTMLCanvasElement()
        ..width = targetW
        ..height = targetH;

      final ctx = canvas.context2D;
      ctx.drawImage(image, 0, 0, targetW, targetH);

      final compressedUrl = canvas.toDataURL('image/jpeg', quality.toJS);
      final commaIdx = compressedUrl.indexOf(',');
      if (commaIdx == -1) {
        completer.complete(null);
        return;
      }
      completer.complete(compressedUrl.substring(commaIdx + 1));
    }).toJS,
  );

  image.src = dataUrl;
  return completer.future;
}
