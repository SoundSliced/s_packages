import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:s_packages/s_spreadsheet/s_spreadsheet.dart';

// Regression coverage for the scroll-button row overflowing a slot narrower than
// its two default buttons (a 31 px RenderFlex overflow at a 320 px phone width).
void main() {
  Future<void> pumpIn(WidgetTester tester, double width) async {
    final controller = SSpreadsheetHorizontalSyncController();
    addTearDown(controller.dispose);
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Center(
            child: SizedBox(
              width: width,
              child: SSpreadsheetHorizontalScrollButtons(
                controller: controller,
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pump();
  }

  testWidgets(
    'buttons fit a slot narrower than both buttons without overflow',
    (tester) async {
      await pumpIn(tester, 29);
      expect(tester.takeException(), isNull);
      expect(find.byType(FittedBox), findsOneWidget);
    },
  );

  testWidgets('zoom controls scale down in a slot narrower than the controls', (
    tester,
  ) async {
    final zoom = SSpreadsheetZoomController();
    addTearDown(zoom.dispose);
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Center(
            child: SizedBox(
              width: 12,
              child: SSpreadsheetZoomControls(controller: zoom),
            ),
          ),
        ),
      ),
    );
    await tester.pump();
    expect(tester.takeException(), isNull);
  });

  testWidgets('buttons keep their spread layout in a wide slot', (
    tester,
  ) async {
    await pumpIn(tester, 400);
    expect(tester.takeException(), isNull);
    expect(find.byType(FittedBox), findsNothing);
  });
}
