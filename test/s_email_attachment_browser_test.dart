@TestOn('browser')
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:s_packages/s_email_attachment/s_email_attachment.dart';

void main() {
  test('canCopyImage reads browser support without throwing', () {
    expect(() => SEmailAttachment.canCopyImage, returnsNormally);
    expect(SEmailAttachment.canCopyImage, isA<bool>());
  });
}
