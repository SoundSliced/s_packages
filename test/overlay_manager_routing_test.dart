import 'package:flutter/gestures.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:s_packages/s_packages.dart';

// PopThis, BubbleLabel, SContextMenu and KeyboardOverlay must draw through
// OverlayInterleaveManager, so their layers are visible in the manager's list.

List<String> _layerIdsWith(String prefix) => OverlayInterleaveManager.layers
    .map((layer) => layer.id)
    .where((id) => id.startsWith(prefix))
    .toList();

Widget _app(Widget home) {
  return MaterialApp(
    builder: (context, child) => Modal.appBuilder(context, child!),
    home: Scaffold(body: home),
  );
}

void main() {
  setUp(OverlayInterleaveManager.teardownHost);
  tearDown(OverlayInterleaveManager.teardownHost);

  group('PopThis toasts', () {
    testWidgets('error message toast shows and is removed by dismiss', (
      tester,
    ) async {
      await tester.pumpWidget(_app(const Text('home')));

      PopThis.showErrorOverlay(
        errorMessage: 'error-probe',
        duration: const Duration(seconds: 2),
      );
      await tester.pump(const Duration(milliseconds: 300));
      await tester.pump();

      expect(find.text('error-probe'), findsOneWidget);
      expect(_layerIdsWith('pop_this_'), hasLength(1));

      PopThis.dismissPopThis();
      await tester.pump();

      expect(_layerIdsWith('pop_this_'), isEmpty);
      expect(find.text('error-probe'), findsNothing);
      await tester.pump(const Duration(seconds: 5));
    });

    testWidgets('success message toast shows and is removed by dismiss', (
      tester,
    ) async {
      await tester.pumpWidget(_app(const Text('home')));

      PopThis.showSuccessOverlay(
        successMessage: 'success-probe',
        duration: const Duration(seconds: 2),
      );
      await tester.pump(const Duration(milliseconds: 300));
      await tester.pump();

      expect(find.text('success-probe'), findsOneWidget);
      expect(_layerIdsWith('pop_this_'), hasLength(1));

      PopThis.dismissPopThis();
      await tester.pump();

      expect(_layerIdsWith('pop_this_'), isEmpty);
      expect(find.text('success-probe'), findsNothing);
      await tester.pump(const Duration(seconds: 5));
    });

    testWidgets('flash error overlay is removed by its dismiss handle', (
      tester,
    ) async {
      await tester.pumpWidget(_app(const Text('home')));

      PopThis.showErrorOverlay(duration: const Duration(seconds: 1));
      await tester.pump();
      expect(_layerIdsWith('pop_this_'), hasLength(1));

      PopThis.dismissErrorOverlay();
      await tester.pump();
      expect(_layerIdsWith('pop_this_'), isEmpty);
      await tester.pump(const Duration(seconds: 2));
    });
  });

  testWidgets('BubbleLabel background and bubble are manager layers', (
    tester,
  ) async {
    late BuildContext ctx;
    await tester.pumpWidget(
      _app(
        Builder(
          builder: (context) {
            ctx = context;
            return const Center(child: Text('anchor'));
          },
        ),
      ),
    );

    await BubbleLabel.show(
      context: ctx,
      bubbleContent: BubbleLabelContent(child: const Text('bubble-text')),
      animate: false,
    );
    await tester.pumpAndSettle();

    final ids = _layerIdsWith('bubble_label_');
    expect(ids, hasLength(2));
    expect(ids.first, contains('background'));
    expect(ids.last, contains('bubble'));
    expect(find.text('bubble-text'), findsOneWidget);

    await BubbleLabel.dismiss(animate: false);
    await tester.pumpAndSettle();

    expect(_layerIdsWith('bubble_label_'), isEmpty);
    expect(find.text('bubble-text'), findsNothing);
  });

  group('SContextMenu', () {
    const menuKey = ValueKey('menu');

    Widget menu(List<String> labels) {
      return _app(
        Center(
          child: SContextMenu(
            key: menuKey,
            buttons: [
              for (final label in labels)
                SContextMenuItem(label: label, onPressed: () {}),
            ],
            child: const SizedBox(
              width: 120,
              height: 60,
              child: Text('target'),
            ),
          ),
        ),
      );
    }

    testWidgets(
      'opens on secondary click, closes, and re-registers on buttons change',
      (tester) async {
        await tester.pumpWidget(menu(['Alpha']));

        final gesture = await tester.startGesture(
          tester.getCenter(find.text('target')),
          kind: PointerDeviceKind.mouse,
          buttons: kSecondaryMouseButton,
        );
        await gesture.up();
        await tester.pump();
        await tester.pump();

        expect(SContextMenu.hasOpenMenu, isTrue);
        expect(_layerIdsWith('s_context_menu_'), hasLength(1));
        expect(find.text('Alpha'), findsOneWidget);

        // Changing the buttons while open re-registers the layer with a rebuild.
        await tester.pumpWidget(menu(['Beta']));
        await tester.pump();
        await tester.pump();

        expect(_layerIdsWith('s_context_menu_'), hasLength(1));
        expect(find.text('Beta'), findsOneWidget);
        expect(find.text('Alpha'), findsNothing);

        SContextMenu.closeOpenMenu();
        await tester.pump(const Duration(seconds: 2));
        await tester.pump();

        expect(SContextMenu.hasOpenMenu, isFalse);
        expect(_layerIdsWith('s_context_menu_'), isEmpty);
        expect(find.text('Beta'), findsNothing);
      },
    );
  });

  testWidgets('KeyboardOverlay Done accessory shows and is removed', (
    tester,
  ) async {
    late BuildContext ctx;
    await tester.pumpWidget(
      _app(
        Builder(
          builder: (context) {
            ctx = context;
            return const SizedBox.shrink();
          },
        ),
      ),
    );

    KeyboardOverlay.showDoneButtonOverlay(context: ctx);
    await tester.pump();

    expect(find.text('Done'), findsOneWidget);
    expect(
      OverlayInterleaveManager.containsLayer('keyboard_overlay_done'),
      isTrue,
    );

    KeyboardOverlay.removeOverlay();
    await tester.pump();

    expect(find.text('Done'), findsNothing);
    expect(
      OverlayInterleaveManager.containsLayer('keyboard_overlay_done'),
      isFalse,
    );
  });
}
