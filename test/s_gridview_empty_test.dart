import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:s_packages/s_packages.dart';

class _Host extends StatefulWidget {
  const _Host();

  @override
  State<_Host> createState() => _HostState();
}

class _HostState extends State<_Host> {
  int count = 6;

  void setCount(int value) => setState(() => count = value);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: Scaffold(
        body: SizedBox(
          height: 300,
          child: SGridView(
            crossAxisItemCount: 3,
            children: [
              for (var i = 0; i < count; i++)
                SizedBox(height: 40, child: Text('item $i')),
            ],
          ),
        ),
      ),
    );
  }
}

void main() {
  testWidgets('SGridView handles shrinking to zero items without throwing', (
    tester,
  ) async {
    await tester.pumpWidget(const _Host());
    await tester.pump();
    final state = tester.state<_HostState>(find.byType(_Host));

    state.setCount(0);
    await tester.pump();
    await tester.pump();
    expect(tester.takeException(), isNull);

    state.setCount(4);
    await tester.pump();
    await tester.pump();
    expect(tester.takeException(), isNull);
    expect(find.text('item 3'), findsOneWidget);

    // Let staggered row-diff timers drain before teardown.
    await tester.pump(const Duration(seconds: 1));
  });
}
