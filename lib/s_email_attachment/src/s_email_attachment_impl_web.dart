// Web implementation using package:web and dart:js_interop (JS and Wasm).

import 'dart:js_interop';
import 'dart:js_interop_unsafe';
import 'dart:typed_data';

import 'package:web/web.dart' as web;

bool canCopyImage() =>
    web.window.isSecureContext &&
    globalContext.has('ClipboardItem') &&
    web.window.navigator.has('clipboard');

Future<bool> composeWithImage(Uri mailto, Uint8List pngBytes) async {
  // Both browser calls run synchronously, inside the caller's user gesture:
  // clipboard first (it needs the page focused), then the mailto draft.
  JSPromise<JSAny?>? write;
  if (canCopyImage()) {
    try {
      final blob = web.Blob(
        [pngBytes.toJS].toJS,
        web.BlobPropertyBag(type: 'image/png'),
      );
      final items = JSObject()..['image/png'] = blob;
      write = web.window.navigator.clipboard.write(
        [web.ClipboardItem(items)].toJS,
      );
    } catch (_) {
      write = null;
    }
  }

  web.window.location.href = mailto.toString();

  if (write == null) return false;
  try {
    await write.toDart;
    return true;
  } catch (_) {
    return false;
  }
}
