import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:s_packages/s_email_attachment/s_email_attachment.dart';

void main() {
  group('SEmailAttachment.mailtoUri', () {
    test('address only', () {
      expect(
        SEmailAttachment.mailtoUri(to: ' a@b.com ').toString(),
        'mailto:a%40b.com',
      );
    });

    test('encodes spaces as %20 and line breaks as %0D%0A', () {
      final uri = SEmailAttachment.mailtoUri(
        to: 'a@b.com',
        subject: 'Seating plan & roster',
        body: 'Line 1\nLine 2',
      );
      expect(
        uri.toString(),
        'mailto:a%40b.com?subject=Seating%20plan%20%26%20roster&body=Line%201%0D%0ALine%202',
      );
      expect(uri.toString(), isNot(contains('+')));
    });

    test('omits empty subject and body', () {
      expect(
        SEmailAttachment.mailtoUri(
          to: 'a@b.com',
          subject: '',
          body: '',
        ).toString(),
        'mailto:a%40b.com',
      );
    });
  });

  test(
    'non-web: cannot copy images and composeWithImage returns false',
    () async {
      expect(SEmailAttachment.canCopyImage, isFalse);
      expect(
        await SEmailAttachment.composeWithImage(
          to: 'a@b.com',
          pngBytes: Uint8List(0),
        ),
        isFalse,
      );
    },
    testOn: 'vm',
  );
}
