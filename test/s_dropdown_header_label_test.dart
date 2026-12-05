import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:s_packages/s_packages.dart';

// The closed header must show the mapped `customItemsNamesDisplayed` label of
// the selected value — never the raw value (often an opaque id/uuid).

Widget _app(Widget child) => MaterialApp(
  builder: (context, c) => Modal.appBuilder(context, c!),
  home: Scaffold(body: Center(child: child)),
);

void main() {
  setUp(OverlayInterleaveManager.teardownHost);
  tearDown(OverlayInterleaveManager.teardownHost);

  testWidgets('header shows the display label, not the raw value', (
    tester,
  ) async {
    await tester.pumpWidget(
      _app(
        const SDropdown(
          width: 300,
          items: <String>['ea00b03b-5069-42be', 'f1c2'],
          customItemsNamesDisplayed: <String>['E · Early', 'R · Rest'],
          selectedItem: 'ea00b03b-5069-42be',
        ),
      ),
    );
    await tester.pump();

    expect(find.text('E · Early'), findsOneWidget);
    expect(find.text('ea00b03b-5069-42be'), findsNothing);
  });

  testWidgets('selectedItemText still wins over the mapped label', (
    tester,
  ) async {
    await tester.pumpWidget(
      _app(
        const SDropdown(
          width: 300,
          items: <String>['a'],
          customItemsNamesDisplayed: <String>['alpha'],
          selectedItem: 'a',
          selectedItemText: 'custom',
        ),
      ),
    );
    await tester.pump();

    expect(find.text('custom'), findsOneWidget);
    expect(find.text('alpha'), findsNothing);
  });

  testWidgets('falls back to the raw value when no label is mapped', (
    tester,
  ) async {
    await tester.pumpWidget(
      _app(
        const SDropdown(
          width: 300,
          items: <String>['plain'],
          selectedItem: 'plain',
        ),
      ),
    );
    await tester.pump();

    expect(find.text('plain'), findsOneWidget);
  });

  testWidgets(
    'controller selection uses updated labels and missing fallbacks',
    (tester) async {
      final controller = SDropdownController();
      Widget dropdown(List<String> labels) => _app(
        SDropdown(
          width: 300,
          items: const ['uuid-a', 'uuid-b'],
          customItemsNamesDisplayed: labels,
          initialItem: 'uuid-a',
          controller: controller,
        ),
      );
      await tester.pumpWidget(dropdown(const ['Alpha']));
      await tester.pump();
      expect(find.text('Alpha'), findsOneWidget);
      controller.selectItem('uuid-b');
      await tester.pump();
      expect(find.text('uuid-b'), findsOneWidget);
      await tester.pumpWidget(dropdown(const ['Alpha', 'Bravo']));
      await tester.pump();
      expect(find.text('Bravo'), findsOneWidget);
      expect(find.text('uuid-b'), findsNothing);
    },
  );
}
