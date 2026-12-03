import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:s_packages/s_packages.dart';

void main() {
  setUp(() {
    OverlayInterleaveManager.enabled = true;
    PopOverlay.clearAll();
    OverlayInterleaveManager.teardownHost();
  });

  tearDown(() {
    PopOverlay.clearAll();
    OverlayInterleaveManager.teardownHost();
  });

  testWidgets(
    'PopOverlay dismiss barrier uses SInkButton splash and still dismisses',
    (tester) async {
      late BuildContext ctx;
      await tester.pumpWidget(
        MaterialApp(
          builder: (context, child) => Modal.appBuilder(context, child!),
          home: Scaffold(
            body: Builder(
              builder: (context) {
                ctx = context;
                return const SizedBox.expand();
              },
            ),
          ),
        ),
      );

      PopOverlay.addPop(
        PopOverlayContent(
          id: 'splash_pop',
          shouldDismissOnBackgroundTap: true,
          widget: const SizedBox(width: 120, height: 60, child: Text('pop')),
        ),
        context: ctx,
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));

      expect(find.text('pop'), findsOneWidget);

      // The barrier sits behind the popup and fills the screen.
      final barrierInk = find.ancestor(
        of: find.byType(STweenAnimationBuilder<double>),
        matching: find.byType(SInkButton),
      );
      expect(barrierInk, findsWidgets);

      // Press and hold on the barrier: the splash must render mid-press.
      // onTapDown is delayed by kPressTimeout (100ms) because the barrier also
      // listens for long presses, so wait past it before checking.
      final gesture = await tester.startGesture(const Offset(8, 8));
      await tester.pump(const Duration(milliseconds: 150));
      await tester.pump(const Duration(milliseconds: 50));
      final customPaintsWhilePressed = tester
          .widgetList<CustomPaint>(
            find.descendant(
              of: barrierInk.first,
              matching: find.byType(CustomPaint),
            ),
          )
          .where((p) => p.painter != null)
          .length;
      expect(customPaintsWhilePressed, greaterThan(0));

      await gesture.up();
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));

      expect(PopOverlay.isActiveById('splash_pop'), isFalse);
      expect(find.text('pop'), findsNothing);
    },
  );
}
