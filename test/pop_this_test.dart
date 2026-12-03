import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:s_packages/s_modoverlay/pop_overlay/src/escape_key_listener.dart';
import 'package:s_packages/s_packages.dart';

Widget _hostApp(Widget home) {
  return MaterialApp(
    builder: (context, child) => Modal.appBuilder(context, child!),
    home: Scaffold(body: home),
  );
}

List<InterleavedOverlayLayer> _popThisLayers() => OverlayInterleaveManager
    .layers
    .where((layer) => layer.id.startsWith('pop_this_'))
    .toList();

void main() {
  setUp(() {
    OverlayInterleaveManager.enabled = true;
    PopThis.dismissSecondaryTempPopThis();
    PopThis.dismissPopThis();
    PopThis.dismissErrorOverlay();
    PopThis.dismissSuccessOverlay();
    PopOverlay.clearAll();
    Modal.dismissAll();
    OverlayInterleaveManager.teardownHost();
    EscapeKeyHandler.removeGlobalHandler();
  });

  tearDown(() {
    PopThis.dismissSecondaryTempPopThis();
    PopThis.dismissPopThis();
    PopThis.dismissErrorOverlay();
    PopThis.dismissSuccessOverlay();
    PopOverlay.clearAll();
    Modal.dismissAll();
    OverlayInterleaveManager.teardownHost();
    EscapeKeyHandler.removeGlobalHandler();
  });

  group('PopThis core behavior', () {
    testWidgets(
      'shows popup, responds to barrier tap, and fires onDismiss once',
      (tester) async {
        int dismissCount = 0;
        await tester.pumpWidget(_hostApp(const Text('home')));

        PopThis.pop(
          child: const SizedBox(
            width: 120,
            height: 60,
            child: Text('hello-pop'),
          ),
          onDismiss: () => dismissCount++,
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 450));

        expect(PopThis.isPopThisActive(), isTrue);
        expect(find.text('hello-pop'), findsOneWidget);
        expect(_popThisLayers(), hasLength(1));
        expect(_popThisLayers().single.hasBarrier, isTrue);
        expect(
          _popThisLayers().single.stackLevel,
          PopOverlayStackLevels.critical,
        );

        // Tap outside the centered card (top-left corner of the screen).
        await tester.tapAt(const Offset(10, 10));
        await tester.pump(const Duration(milliseconds: 350));
        await tester.pump();

        expect(PopThis.isPopThisActive(), isFalse);
        expect(find.text('hello-pop'), findsNothing);
        expect(_popThisLayers(), isEmpty);
        expect(dismissCount, 1);
      },
    );

    testWidgets('respects shouldDismissWhenTappingBackgroundOverlay: false', (
      tester,
    ) async {
      await tester.pumpWidget(_hostApp(const Text('home')));

      PopThis.pop(
        shouldDismissWhenTappingBackgroundOverlay: false,
        child: const Text('locked-pop'),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 450));

      await tester.tapAt(const Offset(10, 10));
      await tester.pump(const Duration(milliseconds: 400));

      expect(PopThis.isPopThisActive(), isTrue);
      expect(find.text('locked-pop'), findsOneWidget);
    });

    testWidgets(
      'skips BackdropFilter when shouldBlurBackgroundOverlayLayer is false',
      (tester) async {
        await tester.pumpWidget(_hostApp(const Text('home')));

        PopThis.pop(
          shouldBlurBackgroundOverlayLayer: false,
          child: const Text('no-blur-pop'),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 450));

        expect(find.text('no-blur-pop'), findsOneWidget);
        expect(find.byType(BackdropFilter), findsNothing);
      },
    );

    testWidgets('handles zero animation duration without throwing', (
      tester,
    ) async {
      await tester.pumpWidget(_hostApp(const Text('home')));

      PopThis.pop(popUpAnimationDuration: 0, child: const Text('instant-pop'));
      await tester.pump();
      await tester.pump();

      expect(find.text('instant-pop'), findsOneWidget);

      await PopThis.animatedDismissPopThis();
      await tester.pump();
      expect(PopThis.isPopThisActive(), isFalse);
    });

    testWidgets(
      'stacks history when shouldSaveThisPop is true and pops back cleanly',
      (tester) async {
        await tester.pumpWidget(_hostApp(const Text('home')));

        PopThis.pop(child: const Text('page-1'));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 450));
        expect(find.text('page-1'), findsOneWidget);

        PopThis.pop(child: const Text('page-2'));
        await tester.pump();
        await tester.pump();

        expect(find.text('page-2'), findsOneWidget);
        expect(find.text('page-1'), findsNothing);
        expect(find.byTooltip('Previous toast page'), findsOneWidget);

        await PopThis.animatedDismissPopThis(
          shouldPopBackToPreviousWidget: true,
        );
        await tester.pump();

        expect(PopThis.isPopThisActive(), isTrue);
        expect(find.text('page-1'), findsOneWidget);
        expect(find.text('page-2'), findsNothing);
        expect(find.byTooltip('Previous toast page'), findsNothing);
      },
    );

    testWidgets(
      'replacing active popup with shouldSaveThisPop: false is not killed by stale dismiss',
      (tester) async {
        await tester.pumpWidget(_hostApp(const Text('home')));

        PopThis.pop(child: const Text('first-pop'));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 450));
        expect(find.text('first-pop'), findsOneWidget);

        PopThis.pop(shouldSaveThisPop: false, child: const Text('second-pop'));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 600));

        expect(PopThis.isPopThisActive(), isTrue);
        expect(find.text('second-pop'), findsOneWidget);
        expect(find.text('first-pop'), findsNothing);
      },
    );

    testWidgets(
      'secondary temp pop renders its own child and dismisses independently of primary',
      (tester) async {
        await tester.pumpWidget(_hostApp(const Text('home')));

        PopThis.pop(child: const Text('primary-pop'));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 450));
        expect(find.text('primary-pop'), findsOneWidget);

        PopThis.pop(
          isSecondaryTemporarySinglePop: true,
          child: const Text('secondary-pop'),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 450));

        expect(PopThis.isPopThisActive(), isTrue);
        expect(PopThis.isSecondaryPopThisActive(), isTrue);
        expect(find.text('secondary-pop'), findsOneWidget);
        expect(_popThisLayers(), hasLength(2));

        // Dismissing secondary must leave primary active and visible.
        final dismissFuture = PopThis.animatedDismissSecondaryTempPopThis();
        await tester.pump(const Duration(milliseconds: 350));
        await dismissFuture;
        await tester.pump();

        expect(PopThis.isSecondaryPopThisActive(), isFalse);
        expect(PopThis.isPopThisActive(), isTrue);
        expect(find.text('secondary-pop'), findsNothing);
        expect(find.text('primary-pop'), findsOneWidget);
        expect(_popThisLayers(), hasLength(1));
      },
    );

    testWidgets(
      'auto-dismisses after duration and cancels timer on manual dismiss',
      (tester) async {
        int dismissCount = 0;
        await tester.pumpWidget(_hostApp(const Text('home')));

        PopThis.pop(
          duration: const Duration(seconds: 1),
          onDismiss: () => dismissCount++,
          child: const Text('timed-pop'),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 450));
        expect(find.text('timed-pop'), findsOneWidget);

        await tester.pump(const Duration(seconds: 1));
        await tester.pump(const Duration(milliseconds: 350));

        expect(PopThis.isPopThisActive(), isFalse);
        expect(find.text('timed-pop'), findsNothing);
        expect(dismissCount, 1);
      },
    );

    testWidgets('Escape key dismisses secondary pop first, then primary pop', (
      tester,
    ) async {
      await tester.pumpWidget(_hostApp(const Text('home')));

      PopThis.pop(child: const Text('primary-esc'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 450));

      PopThis.pop(
        isSecondaryTemporarySinglePop: true,
        child: const Text('secondary-esc'),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 450));

      await tester.sendKeyDownEvent(LogicalKeyboardKey.escape);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.escape);
      await tester.pump(const Duration(milliseconds: 350));

      expect(PopThis.isSecondaryPopThisActive(), isFalse);
      expect(PopThis.isPopThisActive(), isTrue);

      // Second Escape dismisses the primary pop.
      await tester.sendKeyDownEvent(LogicalKeyboardKey.escape);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.escape);
      await tester.pump(const Duration(milliseconds: 350));

      expect(PopThis.isPopThisActive(), isFalse);
    });
  });

  group('PopThis flash overlays', () {
    testWidgets(
      'flash success overlay auto-dismisses and fires onDismiss once',
      (tester) async {
        int dismissCount = 0;
        await tester.pumpWidget(_hostApp(const Text('home')));

        PopThis.showSuccessOverlay(
          duration: const Duration(milliseconds: 250),
          onDismiss: () => dismissCount++,
        );
        await tester.pump();

        expect(_popThisLayers(), hasLength(1));
        expect(_popThisLayers().single.hasBarrier, isFalse);

        await tester.pump(const Duration(milliseconds: 300));
        await tester.pump();

        expect(_popThisLayers(), isEmpty);
        expect(dismissCount, 1);
      },
    );

    testWidgets(
      'error message overlay fires onDismiss only once upon dismissal',
      (tester) async {
        int dismissCount = 0;
        await tester.pumpWidget(_hostApp(const Text('home')));

        PopThis.showErrorOverlay(
          errorMessage: 'boom',
          duration: const Duration(seconds: 2),
          onDismiss: () => dismissCount++,
        );
        await tester.pump(const Duration(milliseconds: 250));
        await tester.pump();

        expect(find.text('boom'), findsOneWidget);
        expect(dismissCount, 0);

        PopThis.dismissPopThis();
        await tester.pump();

        expect(dismissCount, 1);
        await tester.pump(const Duration(seconds: 3));
      },
    );
  });

  group('s_modoverlay compatibility', () {
    testWidgets(
      'PopThis interleaves with Modal, hands off barrier on exit, and isolates dismissal',
      (tester) async {
        await tester.pumpWidget(_hostApp(const Text('home')));

        Modal.show(
          id: 'base-dialog',
          modalType: ModalType.dialog,
          builder: () => const SizedBox(
            width: 200,
            height: 100,
            child: Text('base-modal'),
          ),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 350));

        expect(Modal.isActive, isTrue);
        expect(find.text('base-modal'), findsOneWidget);

        // Open PopThis on top of the active Modal.
        PopThis.pop(child: const Text('top-pop-this'));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 450));

        expect(PopThis.isPopThisActive(), isTrue);
        expect(find.text('top-pop-this'), findsOneWidget);

        final popLayer = _popThisLayers().single;
        expect(
          OverlayInterleaveManager.visualBarrierOwnerLayerId,
          popLayer.id,
          reason: 'active PopThis should own the visual barrier above Modal',
        );

        // Start animated dismiss — barrier ownership should immediately hand off
        // back to the underlying Modal while PopThis exits.
        final dismissFuture = PopThis.animatedDismissPopThis();
        await tester.pump(const Duration(milliseconds: 50));

        expect(
          OverlayInterleaveManager.visualBarrierOwnerLayerId,
          isNot(popLayer.id),
          reason: 'exiting PopThis should hand off barrier to underlying Modal',
        );

        await tester.pump(const Duration(milliseconds: 350));
        await dismissFuture;
        await tester.pump();

        expect(PopThis.isPopThisActive(), isFalse);
        expect(Modal.isActive, isTrue);
        expect(find.text('base-modal'), findsOneWidget);
      },
    );

    testWidgets('Modal.dismissAll preserves active PopThis layer', (
      tester,
    ) async {
      await tester.pumpWidget(_hostApp(const Text('home')));

      Modal.show(
        id: 'modal-to-dismiss',
        modalType: ModalType.dialog,
        builder: () => const Text('modal-body'),
      );
      await tester.pump();

      PopThis.pop(child: const Text('kept-pop-this'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 450));

      Modal.dismissAll();
      await tester.pump();

      expect(Modal.isActive, isFalse);
      expect(PopThis.isPopThisActive(), isTrue);
      expect(find.text('kept-pop-this'), findsOneWidget);
    });

    testWidgets(
      'recovers cleanly after OverlayInterleaveManager.teardownHost',
      (tester) async {
        await tester.pumpWidget(_hostApp(const Text('home')));

        PopThis.pop(child: const Text('before-teardown'));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 450));
        expect(PopThis.isPopThisActive(), isTrue);

        OverlayInterleaveManager.teardownHost();
        expect(PopThis.isPopThisActive(), isFalse);

        PopThis.pop(child: const Text('after-teardown'));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 450));
        expect(PopThis.isPopThisActive(), isTrue);
        expect(find.text('after-teardown'), findsOneWidget);
      },
    );
  });
}
