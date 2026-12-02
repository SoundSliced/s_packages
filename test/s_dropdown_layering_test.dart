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
}
