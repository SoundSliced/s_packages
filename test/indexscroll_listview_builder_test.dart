import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:s_packages/s_packages.dart';

/// Runs one frame the way Flutter web does: `onBeginFrame` then `onDrawFrame`
/// with NO microtask flush in between (unlike `tester.pump`).
void _webFrame(WidgetTester tester) {
  final binding = tester.binding;
  binding.handleBeginFrame(
    Duration(microseconds: binding.clock.now().microsecondsSinceEpoch),
  );
  binding.handleDrawFrame();
}

/// Drives frames until [future] completes.
///
/// `PostFrame.postFrame` (used by every scroll) runs in a post-frame callback,
/// and `addPostFrameCallback` does not schedule a frame on its own, so a plain
/// `pump` loop leaves the scroll pending forever.
Future<void> _settleScroll(WidgetTester tester, Future<void> future) async {
  var done = false;
  future.then<void>((_) => done = true);
  for (var i = 0; i < 120 && !done; i++) {
    tester.binding.scheduleFrame();
    await tester.pump(const Duration(milliseconds: 16));
  }
  expect(done, isTrue, reason: 'the scroll future never completed');
  await tester.pumpAndSettle();
}

class _Host extends StatefulWidget {
  const _Host({
    super.key,
    required this.labels,
    this.controller,
    this.indexToScrollTo,
    this.onScrolledTo,
    this.height,
  });
  final List<String> labels;
  final IndexedScrollController? controller;
  final int? indexToScrollTo;
  final void Function(int)? onScrolledTo;
  final double? height;
  @override
  State<_Host> createState() => _HostState();
}

class _HostState extends State<_Host> {
  late List<String> labels = widget.labels;
  void setLabels(List<String> next) => setState(() => labels = next);

  @override
  Widget build(BuildContext context) {
    final current = labels;
    final list = IndexScrollListViewBuilder(
      controller: widget.controller,
      itemCount: current.length,
      indexToScrollTo: widget.indexToScrollTo,
      itemKeyBuilder: (i) => ValueKey(current[i]),
      onScrolledTo: widget.onScrolledTo ?? (_) {},
      itemBuilder: (context, i) =>
          SizedBox(height: 20, child: Text(current[i])),
    );
    return MaterialApp(
      home: Scaffold(
        body: widget.height == null
            ? list
            : Align(
                alignment: Alignment.topLeft,
                child: SizedBox(height: widget.height, width: 300, child: list),
              ),
      ),
    );
  }
}

void main() {
  testWidgets(
    'a structural reset in the frame row insertions complete does not '
    'dispose an AnimationController twice (Flutter web frame ordering)',
    (tester) async {
      final host = GlobalKey<_HostState>();
      await tester.pumpWidget(
        _Host(key: host, labels: const ['a', 'b', 'c', 'd']),
      );

      // Small change (< 30% new keys): an animated insertion (default 400ms).
      host.currentState!.setLabels(const ['a', 'b', 'c', 'd', 'e']);
      await tester.pump();

      // Let the insertion's time run out without a frame, so the next frame's
      // tick completes it.
      await tester.binding.delayed(const Duration(seconds: 1));

      // Mostly-new key set (> 30% changed) => structural reset, applied in the
      // very frame whose tick completes the insertion above.
      host.currentState!.setLabels(const ['x', 'y', 'z']);
      _webFrame(tester);
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.text('x'), findsOneWidget);
      expect(find.text('y'), findsOneWidget);
      expect(find.text('z'), findsOneWidget);
      for (final gone in ['a', 'b', 'c', 'd', 'e']) {
        expect(find.text(gone), findsNothing);
      }
    },
  );

  testWidgets(
    'shrinking the row count mid-animation never asks the row builders for '
    'a stale index',
    (tester) async {
      final host = GlobalKey<_HostState>();
      // 20 → 18 rows keeps the key-based diff (removals staggered over several
      // frames) rather than a structural reset, so the AnimatedList still holds
      // the removed rows' slots while the callers data has already shrunk.
      final labels = List.generate(20, (i) => 'row$i');
      await tester.pumpWidget(_Host(key: host, labels: labels));

      host.currentState!.setLabels(labels.sublist(0, 18));
      await tester.pump();

      // The exiting rows keep rendering what they last showed...
      expect(tester.takeException(), isNull);
      expect(find.text('row18'), findsOneWidget);
      expect(find.text('row19'), findsOneWidget);

      // ...and are gone once their removals have played out.
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.byType(Text), findsNWidgets(18));
      expect(find.text('row17'), findsOneWidget);
      expect(find.text('row18'), findsNothing);
      expect(find.text('row19'), findsNothing);
    },
  );

  testWidgets('a structural reset shows exactly the new rows', (tester) async {
    final host = GlobalKey<_HostState>();
    await tester.pumpWidget(_Host(key: host, labels: const ['a', 'b', 'c']));

    host.currentState!.setLabels(const ['d', 'e']);
    await tester.pump();

    expect(find.text('d'), findsOneWidget);
    expect(find.text('e'), findsOneWidget);
    for (final gone in ['a', 'b', 'c']) {
      expect(find.text(gone), findsNothing);
    }
    await tester.pumpAndSettle();
    expect(find.byType(Text), findsNWidgets(2));
  });

  testWidgets(
    'an update arriving during an in-flight staggered removal is replayed '
    'instead of dropped',
    (tester) async {
      final host = GlobalKey<_HostState>();
      final labels = List.generate(20, (i) => 'row$i');
      await tester.pumpWidget(_Host(key: host, labels: labels));

      // 20 -> 15 rows: removals are staggered, so the diff stays in flight.
      host.currentState!.setLabels(labels.sublist(0, 15));
      await tester.pump();

      // A second update lands while those removals are still animating.
      host.currentState!.setLabels([...labels.sublist(0, 15), 'new1', 'new2']);
      await tester.pump();

      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.text('new1'), findsOneWidget);
      expect(find.text('new2'), findsOneWidget);
      expect(find.byType(Text), findsNWidgets(17));
    },
  );

  testWidgets('an index the mapping rejects never reports a scroll', (
    tester,
  ) async {
    final controller = IndexedScrollController(
      maxFramePasses: 0,
      endOfFramePasses: 1,
    );
    addTearDown(controller.dispose);
    final owner = Object();
    controller.setIndexMapping(
      owner,
      (index) => index == 3 ? null : (index: index, itemCount: 10),
    );

    final reported = <int>[];
    await tester.pumpWidget(
      _Host(
        labels: List.generate(10, (i) => 'row$i'),
        controller: controller,
        onScrolledTo: reported.add,
      ),
    );
    await tester.pumpAndSettle();

    await _settleScroll(tester, controller.scrollToIndex(3, itemCount: 10));
    expect(controller.programmaticScrollIndex.value, isNull);
    expect(reported, isEmpty);

    await _settleScroll(tester, controller.scrollToIndex(4, itemCount: 10));
    expect(controller.programmaticScrollIndex.value, 4);
    expect(reported, [4]);
  });

  testWidgets('an empty list never requests a negative index', (tester) async {
    final controller = IndexedScrollController();
    addTearDown(controller.dispose);
    final reported = <int>[];
    await tester.pumpWidget(
      _Host(
        labels: const [],
        controller: controller,
        indexToScrollTo: 0,
        onScrolledTo: reported.add,
      ),
    );
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(controller.programmaticScrollIndex.value, isNull);
    expect(reported, isEmpty);
  });

  testWidgets('scrolling to a far, unbuilt index lands on that row', (
    tester,
  ) async {
    final controller = IndexedScrollController(
      alignment: 0.2,
      duration: const Duration(milliseconds: 50),
      maxFramePasses: 0,
      endOfFramePasses: 1,
    );
    addTearDown(controller.dispose);
    final labels = List.generate(500, (i) => 'row$i');
    await tester.pumpWidget(
      _Host(
        labels: labels,
        controller: controller,
        height: 200,
        onScrolledTo: (_) {},
      ),
    );
    await tester.pumpAndSettle();

    await _settleScroll(tester, controller.scrollToIndex(400, itemCount: 500));
    expect(tester.takeException(), isNull);
    expect(find.text('row400'), findsOneWidget);
    expect(find.text('row0'), findsNothing);

    // Scrolling back exercises the registry after hundreds of keys were
    // registered and unregistered.
    await _settleScroll(tester, controller.scrollToIndex(5, itemCount: 500));
    expect(tester.takeException(), isNull);
    expect(find.text('row5'), findsOneWidget);
  });

  testWidgets('keepVisibleAtStart leaves a visible row in place, explicit '
      'realigns it', (tester) async {
    final explicit = IndexedScrollController(
      duration: const Duration(milliseconds: 50),
      alignment: 0.2,
      maxFramePasses: 0,
      endOfFramePasses: 1,
    );
    addTearDown(explicit.dispose);
    await tester.pumpWidget(
      _Host(
        labels: List.generate(50, (i) => 'row$i'),
        controller: explicit,
        height: 200,
      ),
    );
    await tester.pumpAndSettle();
    await _settleScroll(tester, explicit.scrollToIndex(3, itemCount: 50));
    expect(explicit.controller.offset, greaterThan(0));

    final keepVisible = IndexedScrollController(
      duration: const Duration(milliseconds: 50),
      alignment: 0.2,
      alignmentPolicy: ScrollPositionAlignmentPolicy.keepVisibleAtStart,
      maxFramePasses: 0,
      endOfFramePasses: 1,
    );
    addTearDown(keepVisible.dispose);
    await tester.pumpWidget(
      _Host(
        key: GlobalKey<_HostState>(),
        labels: List.generate(50, (i) => 'row$i'),
        controller: keepVisible,
        height: 200,
      ),
    );
    await tester.pumpAndSettle();
    await _settleScroll(tester, keepVisible.scrollToIndex(3, itemCount: 50));
    expect(keepVisible.controller.offset, 0);
  });
}
