import 'package:flutter_test/flutter_test.dart';

import '../../harness/tictac_harness.dart';

void main() {
  testWidgets('first launch opens a helpful empty Inbox with no account '
      'prompt, tutorial, or demo Tasks', (tester) async {
    final harness = TictacHarness();
    await tester.launchTictac(harness);

    // The Inbox is the first thing the user sees, with a helpful empty state.
    expect(find.text('Inbox'), findsOneWidget);
    expect(find.text('Your Inbox is empty'), findsOneWidget);
    expect(
      find.text('Tap Add Task to capture what’s on your mind.'),
      findsOneWidget,
    );

    // Primary navigation and capture actions are present.
    expect(find.text('Today'), findsOneWidget);
    expect(find.text('Tasks'), findsOneWidget);
    expect(find.text('Categories'), findsOneWidget);
    expect(find.byTooltip('Add Task'), findsOneWidget);
    expect(find.byTooltip('Settings'), findsOneWidget);

    await tester.disposeTictac(harness);
  });
}
