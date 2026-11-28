import 'package:flutter_test/flutter_test.dart';

import '../../harness/tictac_harness.dart';

void main() {
  testWidgets('Today, Tasks, and Categories are reachable through bottom '
      'navigation, and Settings from the top app bar', (tester) async {
    final harness = TictacHarness();
    await tester.launchTictac(harness);

    // Bottom navigation reaches each destination.
    await tester.tap(find.text('Today'));
    await tester.pumpAndSettle();
    expect(find.text('Nothing due today'), findsOneWidget);

    await tester.tap(find.text('Tasks'));
    await tester.pumpAndSettle();
    expect(find.text('No tasks yet'), findsOneWidget);

    await tester.tap(find.text('Categories'));
    await tester.pumpAndSettle();
    expect(find.text('Uncategorized tasks'), findsOneWidget);

    // Categories reaches Inbox; captured Tasks remain visible there.
    await tester.tap(find.text('Inbox'));
    await tester.pumpAndSettle();
    expect(find.text('Your Inbox is empty'), findsOneWidget);

    // Settings opens from the top app bar.
    await tester.tap(find.byTooltip('Settings'));
    await tester.pumpAndSettle();
    expect(find.text('About Tictac'), findsOneWidget);

    await tester.disposeTictac(harness);
  });
}
