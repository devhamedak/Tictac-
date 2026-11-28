import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../harness/tictac_harness.dart';

void main() {
  testWidgets('with reduced motion enabled, capture still works without '
      'animated transitions', (tester) async {
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);

    final harness = TictacHarness();
    await tester.launchTictac(harness);

    // The quick-add sheet appears without waiting for a transition.
    await tester.tap(find.byTooltip('Add Task'));
    await tester.pump();
    expect(find.byType(TextField), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'Water the plants');
    await tester.tap(find.text('Add'));
    await tester.pumpAndSettle();

    expect(find.text('Water the plants'), findsOneWidget);

    await tester.disposeTictac(harness);
  });
}
