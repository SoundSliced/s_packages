import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:s_packages/s_glow/src/glow2.dart';

// Regression: Glow2 with glowCount >= 2 used to draw one cached Path, mutate it
// and draw again. On the skwasm web renderer that freed a native path still in
// use and froze the page. This pumps several repaints with multiple glows.
void main() {
  testWidgets('Glow2 with several rings repaints without error', (
    tester,
  ) async {
    await tester.pumpWidget(
      const Directionality(
        textDirection: TextDirection.ltr,
        child: Center(
          child: Glow2(
            glowColor: Color(0xFF2962FF),
            glowCount: 3,
            glowRadiusFactor: 0.8,
            repeat: true,
            duration: Duration(milliseconds: 500),
            child: SizedBox(width: 60, height: 60),
          ),
        ),
      ),
    );
    for (var i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 60));
    }
    expect(tester.takeException(), isNull);
  });
}
