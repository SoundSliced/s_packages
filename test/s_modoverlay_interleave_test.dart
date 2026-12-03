// Regression and behavior tests for s_modoverlay's OverlayInterleaveManager,
// activation-order layering, per-layer dismiss barriers, and Escape handling.
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:s_packages/s_modoverlay/pop_overlay/src/escape_key_listener.dart';
import 'package:s_packages/s_packages.dart';

class _StatefulProbe extends StatefulWidget {
  final VoidCallback onInit;
  final VoidCallback onDispose;

  const _StatefulProbe({
    super.key,
    required this.onInit,
    required this.onDispose,
  });

  @override
  State<_StatefulProbe> createState() => _StatefulProbeState();
}

class _StatefulProbeState extends State<_StatefulProbe> {
  @override
  void initState() {
    super.initState();
    widget.onInit();
  }

  @override
  void dispose() {
    widget.onDispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => const SizedBox(width: 10, height: 10);
}

void main() {
  setUp(() {
    OverlayInterleaveManager.enabled = true;
    OverlayInterleaveManager.teardownHost();
    PopOverlay.clearAll();
    Modal.dismissAll();
    EscapeKeyHandler.removeGlobalHandler();
  });

  tearDown(() {
    PopOverlay.clearAll();
    Modal.dismissAll();
    OverlayInterleaveManager.teardownHost();
    EscapeKeyHandler.removeGlobalHandler();
  });

  /// Pumps a host app with Modal.appBuilder and returns a context inside the root Overlay.
  Future<BuildContext> pumpHost(WidgetTester tester) async {
    late BuildContext hostContext;
    await tester.pumpWidget(
      MaterialApp(
        builder: Modal.appBuilder,
        home: Builder(
          builder: (BuildContext context) {
            hostContext = context;
            return const Scaffold(body: SizedBox.shrink());
          },
        ),
      ),
    );
    return hostContext;
  }

  Widget layerMarker(String id) =>
      SizedBox(key: ValueKey<String>('marker-$id'), width: 1, height: 1);

  testWidgets(
    'two layers registered in the same frame are each inserted once',
    (WidgetTester tester) async {
      final BuildContext context = await pumpHost(tester);

      expect(() {
        OverlayInterleaveManager.registerLayer(
          id: 'a',
          activationOrder: 0,
          stackLevel: 0,
          context: context,
          builder: () => layerMarker('a'),
        );
        OverlayInterleaveManager.registerLayer(
          id: 'b',
          activationOrder: 1,
          stackLevel: 0,
          context: context,
          builder: () => layerMarker('b'),
        );
      }, returnsNormally);

      await tester.pump();

      expect(find.byKey(const ValueKey<String>('marker-a')), findsOneWidget);
      expect(find.byKey(const ValueKey<String>('marker-b')), findsOneWidget);
    },
  );

  testWidgets(
    'a layer replaced in the same frame leaves no stale entry behind',
    (WidgetTester tester) async {
      final BuildContext context = await pumpHost(tester);
      int builds = 0;

      void register() {
        OverlayInterleaveManager.registerLayer(
          id: 'a',
          activationOrder: 0,
          stackLevel: 0,
          context: context,
          builder: () {
            builds++;
            return layerMarker('a');
          },
        );
      }

      register();
      OverlayInterleaveManager.unregisterLayer('a');
      register();

      await tester.pump();

      expect(find.byKey(const ValueKey<String>('marker-a')), findsOneWidget);
      expect(builds, 1, reason: 'a stale entry builds a second copy');
    },
  );

  testWidgets(
    'adding a new layer on top preserves mounted State of lower layers',
    (WidgetTester tester) async {
      final BuildContext context = await pumpHost(tester);
      int initCount = 0;
      int disposeCount = 0;

      OverlayInterleaveManager.registerLayer(
        id: 'pop:base',
        activationOrder: 1,
        stackLevel: 100,
        hasBarrier: true,
        context: context,
        builder: () => _StatefulProbe(
          key: const ValueKey('probe-base'),
          onInit: () => initCount++,
          onDispose: () => disposeCount++,
        ),
      );
      await tester.pump();
      expect(initCount, 1);
      expect(disposeCount, 0);

      // Register a higher layer on top — must NOT detach/recreate the base layer.
      OverlayInterleaveManager.registerLayer(
        id: 'dialog:top',
        activationOrder: 2,
        stackLevel: 200,
        hasBarrier: true,
        context: context,
        builder: () => layerMarker('top'),
      );
      await tester.pump();

      expect(initCount, 1, reason: 'lower layer state must not be recreated');
      expect(disposeCount, 0, reason: 'lower layer state must not be disposed');
    },
  );

  testWidgets(
    'barrier ownership ignores non-barrier & invisible layers and hands off smoothly on exit',
    (WidgetTester tester) async {
      final BuildContext context = await pumpHost(tester);

      OverlayInterleaveManager.registerLayer(
        id: 'pop:a',
        activationOrder: 1,
        stackLevel: 100,
        hasBarrier: true,
        context: context,
        builder: () => layerMarker('a'),
      );
      OverlayInterleaveManager.registerLayer(
        id: 'dialog:b',
        activationOrder: 2,
        stackLevel: 200,
        hasBarrier: true,
        context: context,
        builder: () => layerMarker('b'),
      );
      // External dropdown/context-menu layer (hasBarrier defaults to false).
      OverlayInterleaveManager.registerLayer(
        id: 's_dropdown:menu',
        activationOrder: 3,
        stackLevel: 0,
        context: context,
        builder: () => layerMarker('dropdown'),
      );
      // Invisible pop above dialog:b.
      OverlayInterleaveManager.registerLayer(
        id: 'pop:hidden',
        activationOrder: 4,
        stackLevel: 100,
        hasBarrier: true,
        isVisible: false,
        context: context,
        builder: () => layerMarker('hidden'),
      );

      await tester.pump();

      // dialog:b must still own both visual and tap barriers.
      expect(OverlayInterleaveManager.visualBarrierOwnerLayerId, 'dialog:b');
      expect(OverlayInterleaveManager.tapBarrierOwnerLayerId, 'dialog:b');

      // When dialog:b begins exiting, visual & tap ownership immediately hand
      // off/in to pop:a underneath.
      OverlayInterleaveManager.updateLayerState('dialog:b', isExiting: true);
      expect(OverlayInterleaveManager.visualBarrierOwnerLayerId, 'pop:a');
      expect(OverlayInterleaveManager.tapBarrierOwnerLayerId, 'pop:a');

      // When pop:a is the last remaining barrier layer and starts exiting,
      // visual owner stays on pop:a so its barrier can fade out cleanly.
      OverlayInterleaveManager.unregisterLayer('dialog:b');
      OverlayInterleaveManager.updateLayerState('pop:a', isExiting: true);
      expect(OverlayInterleaveManager.visualBarrierOwnerLayerId, 'pop:a');
      expect(OverlayInterleaveManager.tapBarrierOwnerLayerId, isNull);
    },
  );

  testWidgets(
    'Modal.dismissAll preserves active PopOverlay and external layers',
    (WidgetTester tester) async {
      final BuildContext context = await pumpHost(tester);

      PopOverlay.addPop(
        PopOverlayContent(
          id: 'keep_pop',
          shouldAnimatePopup: false,
          widget: const Text('Keep Pop'),
        ),
        context: context,
      );
      OverlayInterleaveManager.registerLayer(
        id: 's_dropdown:keep',
        activationOrder: OverlayActivationOrder.next(),
        stackLevel: 0,
        context: context,
        builder: () => layerMarker('dropdown-keep'),
      );
      Modal.show(
        id: 'temp_dialog',
        modalType: ModalType.dialog,
        builder: () => const Text('Temp Dialog'),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));

      expect(OverlayInterleaveManager.containsLayer('pop:keep_pop'), isTrue);
      expect(OverlayInterleaveManager.containsLayer('s_dropdown:keep'), isTrue);
      expect(
        OverlayInterleaveManager.layers.any((l) => l.id.startsWith('dialog:')),
        isTrue,
      );

      Modal.dismissAll();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(
        OverlayInterleaveManager.layers.any((l) => l.id.startsWith('dialog:')),
        isFalse,
      );
      expect(OverlayInterleaveManager.containsLayer('pop:keep_pop'), isTrue);
      expect(OverlayInterleaveManager.containsLayer('s_dropdown:keep'), isTrue);
      expect(find.text('Keep Pop'), findsOneWidget);

      // Clean up active layers and settle any remaining animation timers before teardown.
      PopOverlay.clearAll();
      OverlayInterleaveManager.teardownHost();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
    },
  );

  testWidgets(
    'Escape key dismisses topmost interleaved Modal or PopOverlay in activation order',
    (WidgetTester tester) async {
      final BuildContext context = await pumpHost(tester);

      PopOverlay.addPop(
        PopOverlayContent(
          id: 'base_pop',
          shouldAnimatePopup: false,
          widget: const Text('Base Pop'),
        ),
        context: context,
      );
      await tester.pump();

      Modal.show(
        id: 'top_dialog',
        modalType: ModalType.dialog,
        isDismissable: true,
        builder: () => const Text('Top Dialog'),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));

      expect(PopOverlay.isActiveById('base_pop'), isTrue);
      expect(Modal.isDialogActive, isTrue);

      // First Escape dismisses the topmost Modal (not the PopOverlay underneath).
      await tester.sendKeyDownEvent(LogicalKeyboardKey.escape);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.escape);
      await tester.pump(const Duration(milliseconds: 400));

      expect(Modal.isDialogActive, isFalse);
      expect(PopOverlay.isActiveById('base_pop'), isTrue);

      // Second Escape dismisses the PopOverlay now on top.
      await tester.sendKeyDownEvent(LogicalKeyboardKey.escape);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.escape);
      await tester.pump(const Duration(milliseconds: 500));

      expect(PopOverlay.isActiveById('base_pop'), isFalse);
    },
  );

  testWidgets(
    'PopOverlay and Modal colored dismiss barriers animate smoothly on appear and disappear',
    (WidgetTester tester) async {
      final BuildContext context = await pumpHost(tester);
      const barrierColor = Color(0x80123456);

      double? barrierOpacity() {
        final coloredBoxFinder = find.byWidgetPredicate(
          (w) => w is ColoredBox && w.color == barrierColor,
        );
        if (coloredBoxFinder.evaluate().isEmpty) return 0.0;
        final opacityFinder = find.ancestor(
          of: coloredBoxFinder,
          matching: find.byType(Opacity),
        );
        if (opacityFinder.evaluate().isEmpty) return null;
        return tester.widget<Opacity>(opacityFinder.first).opacity;
      }

      // 1. PopOverlay barrier fades in from 0 -> 1 (never snaps to 1 on frame 0).
      PopOverlay.addPop(
        PopOverlayContent(
          id: 'fade_pop',
          dismissBarrierColor: barrierColor,
          shouldAnimatePopup: true,
          widget: const Text('Fade Pop'),
        ),
        context: context,
      );
      await tester.pump();
      expect(
        barrierOpacity(),
        lessThan(0.05),
        reason: 'PopOverlay barrier must start faded out on initial frame',
      );

      await tester.pump(const Duration(milliseconds: 100));
      final popMidIn = barrierOpacity()!;
      expect(
        popMidIn,
        greaterThan(0.05),
        reason: 'PopOverlay barrier must animate smoothly during fade-in',
      );
      expect(popMidIn, lessThan(1.0));

      await tester.pump(const Duration(milliseconds: 250));
      expect(barrierOpacity(), closeTo(1.0, 0.01));

      // PopOverlay barrier fades out smoothly from 1 -> 0 (never snaps to 0).
      PopOverlay.removePop('fade_pop');
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 80));
      final popMidOut = barrierOpacity()!;
      expect(
        popMidOut,
        greaterThan(0.05),
        reason: 'PopOverlay barrier must not snap to 0 on exit',
      );
      expect(popMidOut, lessThan(0.99));

      await tester.pump(const Duration(milliseconds: 450));
      expect(PopOverlay.isActiveById('fade_pop'), isFalse);

      // 2. Modal dialog barrier fades in from 0 -> 1 and out from 1 -> 0.
      Modal.show(
        id: 'fade_dialog',
        modalType: ModalType.dialog,
        barrierColor: barrierColor,
        builder: () => const Text('Fade Dialog'),
      );
      await tester.pump();
      expect(
        barrierOpacity(),
        lessThan(0.05),
        reason: 'Modal barrier must start faded out on initial frame',
      );

      await tester.pump(const Duration(milliseconds: 100));
      final modalMidIn = barrierOpacity()!;
      expect(
        modalMidIn,
        greaterThan(0.05),
        reason: 'Modal barrier must animate smoothly during fade-in',
      );
      expect(modalMidIn, lessThan(1.0));

      await tester.pump(const Duration(milliseconds: 250));
      expect(barrierOpacity(), closeTo(1.0, 0.01));

      // Modal barrier fades out smoothly on dismiss.
      final dismissFuture = Modal.dismissDialog(id: 'fade_dialog');
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 80));
      final modalMidOut = barrierOpacity()!;
      expect(
        modalMidOut,
        greaterThan(0.05),
        reason: 'Modal barrier must not snap to 0 on dismiss',
      );
      expect(modalMidOut, lessThan(0.99));

      await tester.pump(const Duration(milliseconds: 400));
      await dismissFuture;
      expect(Modal.isDialogActive, isFalse);
    },
  );
}
