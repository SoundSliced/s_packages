import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:s_packages_example/screens/examples/s_sync_scroll_controller_example_screen.dart';

void main() {
  testWidgets('SSyncScrollController example has no overflow at phone width', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      const MaterialApp(home: SSyncScrollControllerExampleScreen()),
    );
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
  });
}
