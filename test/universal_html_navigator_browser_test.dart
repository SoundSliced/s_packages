@TestOn('browser')
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:s_packages/universal_html.dart' as uhtml;

void main() {
  test('window.navigator reads browser properties without throwing', () {
    final nav = uhtml.window.navigator;
    expect(nav.userAgent, isNotEmpty);
    expect(nav.languages, isA<List<String>>());
    // deviceMemory / doNotTrack are optional and may be null; they must not
    // throw (previously a NoSuchMethodError under dart2wasm).
    expect(() => nav.deviceMemory, returnsNormally);
    expect(() => nav.doNotTrack, returnsNormally);
  });
}
