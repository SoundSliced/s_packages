import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:s_packages/s_packages.dart';

/// Parent that calls setState from SOffstage callbacks, exactly like the
/// example app's event log does.
class _Host extends StatefulWidget {
  const _Host();

  @override
  State<_Host> createState() => _HostState();
}

class _HostState extends State<_Host> {
  bool offstage = false;
  final List<String> log = <String>[];

  void toggle() => setState(() => offstage = !offstage);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: Scaffold(
        body: Column(
          children: [
            Text('log:${log.length}'),
            SOffstage(
              isOffstage: offstage,
              delayBeforeShow: const Duration(milliseconds: 100),
              delayBeforeHide: const Duration(milliseconds: 100),
              showLoadingAfter: const Duration(milliseconds: 150),
              onChanged: (v) => setState(() => log.add('changed:$v')),
              onAnimationComplete: (v) => setState(() => log.add('done:$v')),
              child: const SizedBox(width: 50, height: 50, child: Text('kid')),
            ),
          ],
        ),
      ),
    );
  }
}

void main() {
  testWidgets(
    'parent setState inside onChanged/onAnimationComplete does not throw',
    (tester) async {
      await tester.pumpWidget(const _Host());
      final state = tester.state<_HostState>(find.byType(_Host));

      state.toggle();
      await tester.pump();
      expect(tester.takeException(), isNull);

      await tester.pump(const Duration(milliseconds: 600));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);

      state.toggle();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 600));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);

      expect(state.log, contains('changed:true'));
      expect(state.log, contains('changed:false'));
    },
  );
}
