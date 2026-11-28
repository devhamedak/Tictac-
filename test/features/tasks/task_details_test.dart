import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tictac/src/features/tasks/data/task_repository.dart';
import 'package:tictac/src/features/tasks/domain/task.dart';

import '../../harness/tictac_harness.dart';

void main() {
  testWidgets('tapping a Task opens read-only details with an explicit Edit '
      'action and no editable fields', (tester) async {
    final harness = TictacHarness();
    await tester.launchTictac(harness);

    // Capture a Task through quick-add.
    await tester.tap(find.byTooltip('Add Task'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'Buy milk');
    await tester.tap(find.text('Add'));
    await tester.pumpAndSettle();

    // Tapping the Task opens its details.
    await tester.tap(find.text('Buy milk'));
    await tester.pumpAndSettle();

    // Details are read-only: the title is shown, there is an explicit Edit
    // action, and nothing on the screen is editable.
    expect(find.text('Buy milk'), findsOneWidget);
    expect(find.byTooltip('Edit'), findsOneWidget);
    expect(find.byType(TextField), findsNothing);

    // Back returns to the Inbox unchanged.
    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();
    expect(find.text('Buy milk'), findsOneWidget);

    await tester.disposeTictac(harness);
  });

  testWidgets('URLs in the read-only Description are tappable, and trailing '
      'sentence punctuation stays outside the link', (tester) async {
    final harness = TictacHarness();
    final repo = DriftTaskRepository(harness.database, harness.clock);
    final task = await repo.createTask(title: 'Read docs');
    await repo.updateTask(
      id: task.id,
      title: 'Read docs',
      description: 'See https://example.com/guide. Then continue reading.',
      priority: Priority.none,
    );
    await tester.launchTictac(harness);

    await tester.tap(find.text('Read docs'));
    await tester.pumpAndSettle();

    // The URL is a distinct tappable link, without the sentence's trailing
    // period glued onto it.
    expect(find.text('https://example.com/guide'), findsOneWidget);
    await tester.tap(find.text('https://example.com/guide'));
    await tester.pumpAndSettle();

    expect(
      harness.urlLauncher.launched,
      contains(Uri.parse('https://example.com/guide')),
    );

    await tester.disposeTictac(harness);
  });

  testWidgets('Priority is shown with a label and icon cue in the list and '
      'in details, while None stays quiet', (tester) async {
    final harness = TictacHarness();
    final repo = DriftTaskRepository(harness.database, harness.clock);
    await repo.createTask(title: 'Ring the dentist', priority: Priority.urgent);
    await repo.createTask(title: 'Water the plants');
    await tester.launchTictac(harness);

    // Urgent carries a label and an icon cue, not color alone.
    expect(find.text('Urgent'), findsOneWidget);
    expect(find.byIcon(Icons.priority_high), findsOneWidget);

    // None is visually quiet: no badge next to the unflagged Task.
    expect(find.text('None'), findsNothing);

    // The same cues appear on the details screen.
    await tester.tap(find.text('Ring the dentist'));
    await tester.pumpAndSettle();
    expect(find.text('Urgent'), findsOneWidget);
    expect(find.byIcon(Icons.priority_high), findsOneWidget);

    await tester.disposeTictac(harness);
  });
}
