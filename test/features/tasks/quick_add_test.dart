import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../harness/tictac_harness.dart';

void main() {
  testWidgets('quick-add offers all five Priorities with None as the '
      'default, and the chosen Priority persists across app recreation', (
    tester,
  ) async {
    final harness = TictacHarness();
    await tester.launchTictac(harness);

    await tester.tap(find.byTooltip('Add Task'));
    await tester.pumpAndSettle();

    // Quick-add offers every Priority; None remains the default.
    for (final label in ['None', 'Low', 'Medium', 'High', 'Urgent']) {
      expect(find.text(label), findsOneWidget);
    }

    // Capturing without choosing keeps None, which stays quiet in the list.
    await tester.enterText(find.byType(TextField), 'Quiet task');
    await tester.tap(find.text('Add'));
    await tester.pumpAndSettle();
    expect(find.text('None'), findsNothing);

    // Choosing Urgent shows the emphatic cue next to the new Task.
    await tester.tap(find.byTooltip('Add Task'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'Loud task');
    await tester.tap(find.text('Urgent'));
    await tester.pump();
    await tester.tap(find.text('Add'));
    await tester.pumpAndSettle();

    expect(find.text('Urgent'), findsOneWidget);
    expect(find.byIcon(Icons.priority_high), findsOneWidget);

    // The selected Priority survives app recreation.
    await tester.restartTictac(harness);
    expect(find.text('Urgent'), findsOneWidget);

    await tester.disposeTictac(harness);
  });

  testWidgets('quick-add captures a trimmed Task into the Inbox and it '
      'survives app recreation', (tester) async {
    final harness = TictacHarness();
    await tester.launchTictac(harness);

    // Open the quick-add sheet from the prominent Add Task action.
    await tester.tap(find.byTooltip('Add Task'));
    await tester.pumpAndSettle();

    // Surrounding whitespace is trimmed on save.
    await tester.enterText(find.byType(TextField), '  Buy milk  ');
    await tester.tap(find.text('Add'));
    await tester.pumpAndSettle();

    // The trimmed title now appears in the Inbox.
    expect(find.text('Buy milk'), findsOneWidget);
    expect(find.text('  Buy milk  '), findsNothing);

    // Recreate the app composition root against the same local database.
    await tester.restartTictac(harness);

    // The Task is still intact.
    expect(find.text('Buy milk'), findsOneWidget);

    await tester.disposeTictac(harness);
  });

  testWidgets('quick-add rejects blank and over-length titles without '
      'truncating', (tester) async {
    final harness = TictacHarness();
    await tester.launchTictac(harness);

    await tester.tap(find.byTooltip('Add Task'));
    await tester.pumpAndSettle();

    // Blank (whitespace-only) titles are rejected.
    await tester.enterText(find.byType(TextField), '   ');
    await tester.tap(find.text('Add'));
    await tester.pump();
    expect(find.text('Enter a title.'), findsOneWidget);

    // Over-200-character titles are rejected, never silently truncated.
    await tester.enterText(find.byType(TextField), 'a' * 201);
    await tester.tap(find.text('Add'));
    await tester.pump();
    expect(find.text('Titles can be at most 200 characters.'), findsOneWidget);

    // Dismiss the sheet; no Task was created.
    await tester.tapAt(const Offset(20, 20));
    await tester.pumpAndSettle();
    expect(find.text('Your Inbox is empty'), findsOneWidget);

    await tester.disposeTictac(harness);
  });
}
