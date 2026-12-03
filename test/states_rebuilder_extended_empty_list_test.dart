import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:s_packages/s_packages.dart';

void main() {
  Widget host(Widget child) => MaterialApp(home: Scaffold(body: child));

  testWidgets('empty-list builder / builderState / builderData do not assert', (
    tester,
  ) async {
    const empty = <Injected<dynamic>>[];
    await tester.pumpWidget(
      host(
        Column(
          children: [
            empty.builder(() => const Text('builder-ok')),
            empty.builderState((states) => Text('state-${states.length}')),
            empty.builderData((values) => Text('data-${values.length}')),
          ],
        ),
      ),
    );

    expect(tester.takeException(), isNull);
    expect(find.text('builder-ok'), findsOneWidget);
    expect(find.text('state-0'), findsOneWidget);
    expect(find.text('data-0'), findsOneWidget);
  });

  testWidgets('non-empty builderData still rebuilds on notify', (tester) async {
    final a = RM.inject<int>(() => 1);
    final b = RM.inject<String>(() => 'x');

    await tester.pumpWidget(
      host([a, b].builderData((values) => Text('${values[0]}-${values[1]}'))),
    );
    expect(find.text('1-x'), findsOneWidget);

    a.state = 2;
    await tester.pump();
    expect(find.text('2-x'), findsOneWidget);
  });
}
