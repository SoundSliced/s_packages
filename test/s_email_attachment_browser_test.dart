@TestOn('browser')
library;

import 'dart:js_interop';
import 'dart:js_interop_unsafe';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:s_packages/s_email_attachment/s_email_attachment.dart';
import 'package:web/web.dart' as web;

/// 1x1 transparent PNG.
final Uint8List _png = Uint8List.fromList(const [
  0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A, 0x00, 0x00, 0x00, 0x0D,
  0x49, 0x48, 0x44, 0x52, 0x00, 0x00, 0x00, 0x01, 0x00, 0x00, 0x00, 0x01,
  0x08, 0x06, 0x00, 0x00, 0x00, 0x1F, 0x15, 0xC4, 0x89, 0x00, 0x00, 0x00,
  0x0A, 0x49, 0x44, 0x41, 0x54, 0x78, 0x9C, 0x63, 0x00, 0x01, 0x00, 0x00,
  0x05, 0x00, 0x01, 0x0D, 0x0A, 0x2D, 0xB4, 0x00, 0x00, 0x00, 0x00, 0x49,
  0x45, 0x4E, 0x44, 0xAE, 0x42, 0x60, 0x82,
]);

void main() {
  test('canCopyImage reads browser support without throwing', () {
    expect(() => SEmailAttachment.canCopyImage, returnsNormally);
    expect(SEmailAttachment.canCopyImage, isA<bool>());
  });

  test('an unsettled clipboard write returns false instead of hanging', () async {
    // Safari 27.2 leaves the write promise unsettled when the document is
    // unfocused (measured). A never-settling promise models exactly that, so
    // this pins the bounded wait: the caller must always get an answer.
    final clipboard = web.window.navigator.clipboard as JSObject;
    final never = (globalContext['Promise'] as JSFunction)
        .callAsConstructor<JSAny>(((JSFunction? resolve, JSFunction? reject) {})
            .toJS);
    clipboard.setProperty(
      'write'.toJS,
      ((JSAny? data) => never).toJS,
    );
    addTearDown(() => clipboard.delete('write'.toJS));

    final started = DateTime.now();
    final copied = await SEmailAttachment.composeWithImage(
      to: 'someone@example.com',
      pngBytes: _png,
      subject: 's',
      body: 'b',
    ).timeout(const Duration(seconds: 20));
    final took = DateTime.now().difference(started);

    expect(copied, isFalse);
    expect(took, lessThan(const Duration(seconds: 10)));
  });
}
