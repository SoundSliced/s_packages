import 'package:flutter_test/flutter_test.dart';
import 'package:s_packages/s_packages.dart';

void main() {
  tearDown(() {
    SPackagesWebRenderer.adviseSkwasm = true;
    SPackagesWebRenderer.debugResetAdvice();
  });

  test('advisor is silent off the web (VM test host)', () {
    final printed = <String?>[];
    final original = debugPrint;
    debugPrint = (String? message, {int? wrapWidth}) => printed.add(message);
    try {
      SPackagesWebRenderer.debugAdviseSkwasm();
    } finally {
      debugPrint = original;
    }
    expect(SPackagesWebRenderer.isCanvasKit, isFalse);
    expect(SPackagesWebRenderer.isSkwasm, isFalse);
    expect(printed, isEmpty);
  });

  test('adviseSkwasm can be disabled', () {
    SPackagesWebRenderer.adviseSkwasm = false;
    expect(SPackagesWebRenderer.debugAdviseSkwasm, returnsNormally);
  });
}
