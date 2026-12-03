import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:s_packages/s_packages.dart';

// An SDropdown menu must stay usable when it is hosted in a modoverlay layer
// and another modoverlay layer (a snackbar) is stacked after it. Before the
// menu was registered with OverlayInterleaveManager, this threw Flutter's
// "LeaderLayer anchor must come before FollowerLayer" assertion.

Widget _app(Widget Function(BuildContext) home) {
  return MaterialApp(
    builder: (context, child) => Modal.appBuilder(context, child!),
    home: Builder(builder: (context) => Scaffold(body: home(context))),
  );
}

const SDropdown _dropdown = SDropdown(
  items: <String>['a', 'b', 'c'],
  customItemsNamesDisplayed: <String>['alpha', 'beta', 'gamma'],
  hintText: 'pick',
  width: 300,
);

void main() {
  setUp(OverlayInterleaveManager.teardownHost);
  tearDown(OverlayInterleaveManager.teardownHost);

  testWidgets('SDropdown menu in a Modal dialog stays open after a snackbar', (
    tester,
  ) async {
    late BuildContext ctx;
    await tester.pumpWidget(
      _app((BuildContext c) {
        ctx = c;
        return const SizedBox.shrink();
      }),
    );

    Modal.show(
      context: ctx,
      modalType: ModalType.dialog,
      id: 'sdropdown-host-dialog',
      isDismissable: true,
      blockBackgroundInteraction: true,
      barrierColor: Colors.black26,
      builder: ([_]) => const Material(child: Center(child: _dropdown)),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byType(SDropdown));
    await tester.pumpAndSettle();
    expect(find.text('beta'), findsOneWidget);

    Modal.showSnackbar(
      context: ctx,
      text: 'snack-probe',
      position: Alignment.center,
    );
    await tester.pumpAndSettle();
    expect(find.text('beta'), findsOneWidget);
  });

  testWidgets(
    'SDropdown menu in a PopOverlay pop stays open after a snackbar',
    (tester) async {
      late BuildContext ctx;
      await tester.pumpWidget(
        _app((BuildContext c) {
          ctx = c;
          return const SizedBox.shrink();
        }),
      );

      PopOverlay.addPop(
        PopOverlayContent(
          id: 'sdropdown-host-pop',
          widget: const Material(child: _dropdown),
        ),
        context: ctx,
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byType(SDropdown));
      await tester.pumpAndSettle();
      expect(find.text('beta'), findsOneWidget);

      Modal.showSnackbar(
        context: ctx,
        text: 'snack-probe',
        position: Alignment.center,
      );
      await tester.pumpAndSettle();
      expect(find.text('beta'), findsOneWidget);
    },
  );

  testWidgets(
    'SDropdown aligns expanded items centerLeft by default and keeps chevron visible alongside clear icon when selected',
    (tester) async {
      String? selected = 'a';
      await tester.pumpWidget(
        _app((BuildContext c) {
          return DefaultTextStyle(
            style: const TextStyle(color: Colors.black),
            textAlign: TextAlign.center,
            child: StatefulBuilder(
              builder: (context, setState) {
                return Center(
                  child: SDropdown(
                    items: const <String>['a', 'b', 'c'],
                    selectedItem: selected,
                    showClearButton: true,
                    width: 240,
                    onChanged: (value) => setState(() => selected = value),
                  ),
                );
              },
            ),
          );
        }),
      );
      await tester.pumpAndSettle();

      // With a selection present, BOTH the clear icon and the dropdown chevron
      // must be visible in the header so it remains clearly identifiable as a dropdown.
      expect(find.byIcon(Icons.close), findsOneWidget);
      expect(find.byIcon(Icons.keyboard_arrow_down), findsOneWidget);

      // Expand and verify items are aligned centerLeft with left text alignment
      // despite the ancestor DefaultTextStyle(textAlign: TextAlign.center).
      await tester.tap(find.byType(SDropdown));
      await tester.pumpAndSettle();

      final itemTextFinder = find.text('b');
      expect(itemTextFinder, findsOneWidget);
      expect(tester.widget<Text>(itemTextFinder).textAlign, TextAlign.left);

      final itemContainer = tester.widget<AnimatedContainer>(
        find.ancestor(
          of: itemTextFinder,
          matching: find.byType(AnimatedContainer),
        ),
      );
      expect(itemContainer.alignment, Alignment.centerLeft);

      // Tapping clear removes the selection and clear icon while keeping the chevron.
      await tester.tap(find.byIcon(Icons.close));
      await tester.pumpAndSettle();
      expect(selected, isNull);
      expect(find.byIcon(Icons.close), findsNothing);
      expect(find.byIcon(Icons.keyboard_arrow_down), findsOneWidget);
    },
  );

  testWidgets(
    'SDropdown does not overflow in narrow widths when selected with clear button',
    (tester) async {
      await tester.pumpWidget(
        _app((BuildContext c) {
          return const Center(
            child: SizedBox(
              width: 68,
              child: SDropdown(
                items: <String>['a', 'b', 'c'],
                selectedItem: 'a',
                showClearButton: true,
              ),
            ),
          );
        }),
      );
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.byIcon(Icons.close), findsOneWidget);
      expect(find.byIcon(Icons.keyboard_arrow_down), findsOneWidget);
    },
  );
}
