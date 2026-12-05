import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:s_packages/s_spreadsheet/s_spreadsheet.dart';

// Row groups: full-width banners, tap to collapse/expand, sticky pinning
// (current group at the top, upcoming groups stacked at the bottom).

const _groups = <SSpreadsheetRowGroup>[
  SSpreadsheetRowGroup(id: 'a', title: 'ATCO', rowCount: 20),
  SSpreadsheetRowGroup(id: 'b', title: 'ATSA', rowCount: 3),
];

Widget _sheet({
  GlobalKey<SSpreadsheetState>? key,
  List<SSpreadsheetRowGroup> groups = _groups,
  void Function(Object, bool)? onToggled,
  Set<Object>? collapsedIds,
  int groupStartIndex = 0,
  bool collapsible = true,
}) {
  final rowCount =
      groupStartIndex + groups.fold<int>(0, (s, g) => s + g.rowCount);
  return MaterialApp(
    home: Scaffold(
      body: Center(
        child: SizedBox(
          width: 400,
          height: 300,
          child: SSpreadsheet(
            key: key,
            rowCount: rowCount,
            columnCount: 3,
            headerHeight: 40,
            rowHeaderWidth: 60,
            rowHeightBuilder: (_) => 40,
            columnWidthBuilder: (_) => 100,
            enableRowAnimations: false,
            rowGroups: groups,
            rowGroupsStartIndex: groupStartIndex,
            collapsibleRowGroups: collapsible,
            collapsedRowGroupIds: collapsedIds,
            onRowGroupToggled: onToggled,
            rowHeaderBuilder: (_, r) => Text('row$r'),
            cellBuilder: (_, r, c) => Text('c$r-$c'),
          ),
        ),
      ),
    ),
  );
}

void main() {
  testWidgets('ungrouped rows precede a non-interactive sticky banner', (
    tester,
  ) async {
    final key = GlobalKey<SSpreadsheetState>();
    final toggles = <(Object, bool)>[];
    await tester.pumpWidget(
      _sheet(
        key: key,
        groupStartIndex: 8,
        collapsible: false,
        groups: const [
          SSpreadsheetRowGroup(
            id: 'night',
            title: 'Night Flying',
            rowCount: 20,
            badge: '',
          ),
        ],
        onToggled: (id, collapsed) => toggles.add((id, collapsed)),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('row0'), findsOneWidget);
    expect(key.currentState!.hitTest(100, 50, 400, 300).rowIndex, 0);
    expect(find.text('Night Flying'), findsOneWidget);
    await tester.tap(find.text('Night Flying'));
    await tester.pumpAndSettle();
    expect(toggles, isEmpty);
    expect(key.currentState!.isRowGroupCollapsed('night'), isFalse);
    await tester.drag(find.text('row3'), const Offset(0, -360));
    await tester.pumpAndSettle();
    expect(find.text('row0'), findsNothing);
    final sheetTop = tester.getTopLeft(find.byType(SSpreadsheet)).dy;
    expect(
      tester.getTopLeft(find.text('Night Flying')).dy - sheetTop,
      inInclusiveRange(40, 72),
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('collapsing a group preserves ungrouped leading rows', (
    tester,
  ) async {
    final key = GlobalKey<SSpreadsheetState>();
    await tester.pumpWidget(
      _sheet(
        key: key,
        groupStartIndex: 2,
        groups: const [
          SSpreadsheetRowGroup(id: 'night', title: 'Night', rowCount: 3),
        ],
        collapsedIds: const {'night'},
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('row0'), findsOneWidget);
    expect(find.text('row1'), findsOneWidget);
    expect(find.text('row2'), findsNothing);
    expect(key.currentState!.visibleRowIndices, [0, 1]);
  });

  testWidgets('renders banners and the next group pinned at the bottom', (
    tester,
  ) async {
    await tester.pumpWidget(_sheet());
    await tester.pump();

    expect(find.text('ATCO'), findsOneWidget);
    expect(find.text('row0'), findsOneWidget);
    // ATSA lies far below the viewport, yet its banner is stacked at the
    // bottom edge of the body.
    expect(find.text('ATSA'), findsOneWidget);
    final atsaBottom = tester.getBottomLeft(find.text('ATSA')).dy;
    final sheetBottom = tester.getBottomLeft(find.byType(SSpreadsheet)).dy;
    expect(sheetBottom - atsaBottom, lessThan(32));
  });

  testWidgets('current banner sticks to the top while scrolling', (
    tester,
  ) async {
    await tester.pumpWidget(_sheet());
    await tester.pump();

    await tester.drag(find.text('row3'), const Offset(0, -200));
    await tester.pumpAndSettle();

    expect(find.text('row0'), findsNothing);
    expect(find.text('ATCO'), findsOneWidget);
    final sheetTop = tester.getTopLeft(find.byType(SSpreadsheet)).dy;
    final atcoTop = tester.getTopLeft(find.text('ATCO')).dy;
    // Pinned just under the 40px column header.
    expect(atcoTop - sheetTop, inInclusiveRange(40, 72));
  });

  testWidgets('tapping a banner collapses and expands its rows', (
    tester,
  ) async {
    final toggles = <(Object, bool)>[];
    final key = GlobalKey<SSpreadsheetState>();
    await tester.pumpWidget(
      _sheet(key: key, onToggled: (id, c) => toggles.add((id, c))),
    );
    await tester.pump();

    await tester.tap(find.text('ATCO'));
    await tester.pumpAndSettle();
    expect(find.text('row0'), findsNothing);
    expect(find.text('row20'), findsOneWidget); // first ATSA row
    expect(key.currentState!.isRowGroupCollapsed('a'), isTrue);
    expect(toggles, [('a', true)]);

    await tester.tap(find.text('ATCO'));
    await tester.pumpAndSettle();
    expect(find.text('row0'), findsOneWidget);
    expect(toggles.last, ('a', false));
  });

  testWidgets('initiallyCollapsed hides rows; visibleRowIndices skips them', (
    tester,
  ) async {
    final key = GlobalKey<SSpreadsheetState>();
    await tester.pumpWidget(
      _sheet(
        key: key,
        groups: const [
          SSpreadsheetRowGroup(
            id: 'a',
            title: 'ATCO',
            rowCount: 2,
            initiallyCollapsed: true,
          ),
          SSpreadsheetRowGroup(id: 'b', title: 'ATSA', rowCount: 2),
        ],
      ),
    );
    await tester.pump();

    expect(find.text('row0'), findsNothing);
    expect(key.currentState!.visibleRowIndices, [2, 3]);
  });

  testWidgets('all later groups, including empty groups, stack in order', (
    tester,
  ) async {
    final controller = IndexedScrollController();
    addTearDown(controller.dispose);
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Center(
            child: SizedBox(
              width: 400,
              height: 300,
              child: SSpreadsheet(
                rowCount: 30,
                columnCount: 1,
                headerHeight: 40,
                verticalIndexedController: controller,
                enableRowAnimations: false,
                rowHeightBuilder: (r) => r.isEven ? 35 : 45,
                rowGroups: const [
                  SSpreadsheetRowGroup(id: 'a', title: 'Alpha', rowCount: 20),
                  SSpreadsheetRowGroup(id: 'b', title: 'Empty', rowCount: 0),
                  SSpreadsheetRowGroup(id: 'c', title: 'Charlie', rowCount: 5),
                  SSpreadsheetRowGroup(id: 'd', title: 'Delta', rowCount: 5),
                ],
                cellBuilder: (_, r, c) => Text('value$r'),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final alphaY = tester.getTopLeft(find.text('Alpha')).dy;
    final emptyY = tester.getTopLeft(find.text('Empty')).dy;
    final charlieY = tester.getTopLeft(find.text('Charlie')).dy;
    final deltaY = tester.getTopLeft(find.text('Delta')).dy;
    expect(emptyY, greaterThan(alphaY));
    expect(charlieY - emptyY, closeTo(32, 0.1));
    expect(deltaY - charlieY, closeTo(32, 0.1));
    controller.controller.jumpTo(300);
    await tester.pumpAndSettle();
    expect(tester.getTopLeft(find.text('Alpha')).dy, closeTo(alphaY, 0.1));
    expect(tester.getTopLeft(find.text('Empty')).dy, closeTo(emptyY, 0.1));
    controller.controller.jumpTo(600);
    await tester.pumpAndSettle();
    expect(find.text('Empty'), findsOneWidget);
    expect(find.text('Charlie'), findsOneWidget);
    expect(find.text('Delta'), findsOneWidget);
  });

  testWidgets('small viewport keeps upcoming groups in a scrollable footer', (
    tester,
  ) async {
    final controller = IndexedScrollController();
    final key = GlobalKey<SSpreadsheetState>();
    final toggles = <(Object, bool)>[];
    addTearDown(controller.dispose);
    final groups = [
      const SSpreadsheetRowGroup(id: 0, title: 'Current', rowCount: 20),
      for (var i = 1; i <= 8; i++)
        SSpreadsheetRowGroup(id: i, title: 'Future $i', rowCount: 0),
    ];
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Center(
            child: SizedBox(
              width: 400,
              height: 140,
              child: SSpreadsheet(
                key: key,
                rowCount: 20,
                columnCount: 1,
                headerHeight: 40,
                verticalIndexedController: controller,
                enableRowAnimations: false,
                rowHeightBuilder: (_) => 40,
                rowGroups: groups,
                onRowGroupToggled: (id, value) => toggles.add((id, value)),
                cellBuilder: (_, row, _) => Text('value$row'),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final footer = find.byKey(const ValueKey('spreadsheet-group-footer'));
    expect(footer, findsOneWidget);
    expect(find.text('Current'), findsOneWidget);
    expect(find.text('value0'), findsOneWidget);
    final footerTop = tester.getTopLeft(footer).dy;
    expect(tester.getBottomLeft(find.text('Current')).dy, lessThan(footerTop));
    expect(tester.getTopLeft(find.text('value0')).dy, lessThan(footerTop));
    final sheetTop = tester.getTopLeft(find.byType(SSpreadsheet)).dy;
    expect(
      key.currentState!
          .hitTest(100, footerTop - sheetTop + 1, 400, 140)
          .rowIndex,
      isNull,
    );
    await tester.scrollUntilVisible(
      find.text('Future 8'),
      24,
      scrollable: find.descendant(
        of: footer,
        matching: find.byType(Scrollable),
      ),
    );
    expect(find.text('Future 8'), findsOneWidget);
    await tester.ensureVisible(find.text('Future 8'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Future 8'));
    await tester.pumpAndSettle();
    expect(toggles, [(8, true)]);
    expect(find.text('Current'), findsOneWidget);

    controller.controller.jumpTo(800);
    await tester.pumpAndSettle();
    expect(find.text('Future 1'), findsOneWidget);
    expect(
      tester.getTopLeft(find.text('Future 1')).dy,
      lessThan(tester.getTopLeft(footer).dy),
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('controlled collapse changes only when parent rebuilds', (
    tester,
  ) async {
    final changes = <(Object, bool)>[];
    final key = GlobalKey<SSpreadsheetState>();
    await tester.pumpWidget(
      _sheet(
        key: key,
        collapsedIds: const {},
        onToggled: (id, value) => changes.add((id, value)),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('ATCO'));
    await tester.pumpAndSettle();
    expect(changes, [('a', true)]);
    expect(find.text('row0'), findsOneWidget);
    await tester.pumpWidget(
      _sheet(
        key: key,
        collapsedIds: const {'a'},
        onToggled: (id, value) => changes.add((id, value)),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('row0'), findsNothing);
    expect(find.text('row20'), findsOneWidget);
    expect(key.currentState!.isRowGroupCollapsed('a'), isTrue);
  });

  testWidgets('banner hit testing never reports a data row', (tester) async {
    final key = GlobalKey<SSpreadsheetState>();
    await tester.pumpWidget(_sheet(key: key));
    await tester.pumpAndSettle();
    expect(key.currentState!.hitTest(100, 50, 400, 300).rowIndex, isNull);
    expect(key.currentState!.hitTest(100, 80, 400, 300).rowIndex, 0);
    expect(key.currentState!.hitTest(100, 290, 400, 300).rowIndex, isNull);
  });

  testWidgets('selection uses original row indices after a group collapses', (
    tester,
  ) async {
    final selection = SSpreadsheetSelectionController();
    addTearDown(selection.dispose);
    final selected = <int>[];
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SSpreadsheet(
            rowCount: 4,
            columnCount: 1,
            rowHeightBuilder: (_) => 40,
            enableRowAnimations: false,
            selectionController: selection,
            enableTapToSelectRowHeader: true,
            onRowHeaderSelected: (row, _) => selected.add(row),
            rowGroups: const [
              SSpreadsheetRowGroup(
                id: 'a',
                title: 'Alpha',
                rowCount: 2,
                initiallyCollapsed: true,
              ),
              SSpreadsheetRowGroup(id: 'b', title: 'Beta', rowCount: 2),
            ],
            rowHeaderBuilder: (_, row) => Text('header$row'),
            cellBuilder: (_, row, _) => Text('value$row'),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('header2'));
    await tester.pumpAndSettle();
    expect(selected, [2]);
    expect(selection.selectedRowKey, 2);
  });

  testWidgets('default row animations handle collapse and expansion', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Center(
            child: SizedBox(
              width: 400,
              height: 300,
              child: SSpreadsheet(
                rowCount: 6,
                columnCount: 1,
                rowHeightBuilder: (_) => 40,
                rowGroups: const [
                  SSpreadsheetRowGroup(id: 'a', title: 'Alpha', rowCount: 3),
                  SSpreadsheetRowGroup(id: 'b', title: 'Beta', rowCount: 3),
                ],
                cellBuilder: (_, r, c) => Text('value$r'),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Alpha'));
    await tester.pumpAndSettle(const Duration(milliseconds: 100));
    expect(find.text('value0'), findsNothing);
    expect(find.text('value3'), findsOneWidget);
    await tester.tap(find.text('Alpha'));
    await tester.pumpAndSettle(const Duration(milliseconds: 100));
    expect(find.text('value0'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('indexed navigation addresses data rows, not banner slots', (
    tester,
  ) async {
    final controller = IndexedScrollController(
      duration: const Duration(milliseconds: 100),
      alignment: 0,
      alignmentPolicy: ScrollPositionAlignmentPolicy.explicit,
      maxFramePasses: 0,
      endOfFramePasses: 1,
    );
    addTearDown(controller.dispose);
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Center(
            child: SizedBox(
              width: 400,
              height: 300,
              child: SSpreadsheet(
                rowCount: 20,
                columnCount: 1,
                headerHeight: 40,
                rowHeightBuilder: (r) => r.isEven ? 40 : 60,
                verticalIndexedController: controller,
                enableRowAnimations: false,
                rowGroups: const [
                  SSpreadsheetRowGroup(id: 'a', title: 'Alpha', rowCount: 10),
                  SSpreadsheetRowGroup(id: 'b', title: 'Beta', rowCount: 10),
                ],
                cellBuilder: (_, r, c) => Text('value$r'),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    var completed = false;
    controller.scrollToIndex(2, itemCount: 20).then((_) => completed = true);
    for (var i = 0; i < 80 && !completed; i++) {
      tester.binding.scheduleFrame();
      await tester.pump(const Duration(milliseconds: 50));
    }
    expect(
      completed,
      isTrue,
      reason: 'offset: ${controller.controller.offset}',
    );
    expect(controller.programmaticScrollIndex.value, 2);
    // Row 2 starts after a 32px banner and rows of 40px and 60px.
    expect(controller.controller.offset, closeTo(132, 1));
    completed = false;
    controller.scrollToIndex(12, itemCount: 20).then((_) => completed = true);
    for (var i = 0; i < 80 && !completed; i++) {
      tester.binding.scheduleFrame();
      await tester.pump(const Duration(milliseconds: 50));
    }
    expect(completed, isTrue);
    expect(controller.controller.offset, closeTo(664, 1));
  });
}
