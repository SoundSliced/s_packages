import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:s_packages/s_packages.dart';

class _CountingObserver extends NavigatorObserver {
  int pushes = 0;

  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) {
    pushes++;
  }
}

void main() {
  setUp(OverlayInterleaveManager.teardownHost);
  tearDown(OverlayInterleaveManager.teardownHost);

  Future<_CountingObserver> pumpButton(
    WidgetTester tester,
    VoidCallback onTap,
  ) async {
    final observer = _CountingObserver();
    await tester.pumpWidget(
      MaterialApp(
        navigatorObservers: [observer],
        builder: (context, child) => Modal.appBuilder(context, child!),
        home: Scaffold(
          body: Center(
            child: SMaintenanceButton(
              showConfirmation: true,
              onTap: onTap,
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    return observer;
  }

  testWidgets('confirming runs onTap and pushes no route', (tester) async {
    int taps = 0;
    final observer = await pumpButton(tester, () => taps++);
    final int pushesBefore = observer.pushes;

    await tester.tap(find.byType(SMaintenanceButton));
    await tester.pumpAndSettle();
    expect(find.widgetWithText(TextButton, 'Confirm'), findsOneWidget);

    await tester.tap(find.widgetWithText(TextButton, 'Confirm'));
    await tester.pumpAndSettle();

    expect(taps, 1);
    expect(find.widgetWithText(TextButton, 'Confirm'), findsNothing);
    expect(observer.pushes, pushesBefore);
  });

  testWidgets('cancelling closes the dialog without running onTap', (
    tester,
  ) async {
    int taps = 0;
    final observer = await pumpButton(tester, () => taps++);
    final int pushesBefore = observer.pushes;

    await tester.tap(find.byType(SMaintenanceButton));
    await tester.pumpAndSettle();

    await tester.tap(find.widgetWithText(TextButton, 'Cancel'));
    await tester.pumpAndSettle();

    expect(taps, 0);
    expect(find.widgetWithText(TextButton, 'Cancel'), findsNothing);
    expect(observer.pushes, pushesBefore);
  });
}
