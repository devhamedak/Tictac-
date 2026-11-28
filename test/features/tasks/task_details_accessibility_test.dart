import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tictac/src/features/tasks/data/task_repository.dart';
import 'package:tictac/src/features/tasks/domain/task.dart';

import '../../harness/tictac_harness.dart';

void main() {
  testWidgets('details and the editor stay usable with large system fonts, '
      'and Priority cues carry semantic labels', (tester) async {
    final harness = TictacHarness();
    final repo = DriftTaskRepository(harness.database, harness.clock);
    await repo.createTask(title: 'Big text task', priority: Priority.urgent);

    // Simulate a large system font scale.
    tester.platformDispatcher.textScaleFactorTestValue = 1.8;
    addTearDown(() => tester.platformDispatcher.textScaleFactorTestValue = 1);

    await tester.launchTictac(harness);

    // The Priority cue is discoverable through its semantic label, not
    // color alone.
    final cue = tester.getSemantics(find.text('Urgent'));
    expect(cue.label, contains('Urgent'));

    await tester.tap(find.text('Big text task'));
    await tester.pumpAndSettle();

    // Details remain readable: title, Priority cue, and the Edit action
    // with a screen-reader label are all present.
    expect(find.text('Big text task'), findsOneWidget);
    expect(find.text('Urgent'), findsOneWidget);
    final editAction = tester.getSemantics(
      find.widgetWithIcon(IconButton, Icons.edit_outlined),
    );
    expect(editAction.label, contains('Edit'));

    // The editor opens with its fields and Save action available.
    await tester.tap(find.byTooltip('Edit'));
    await tester.pumpAndSettle();
    expect(find.byType(TextField), findsNWidgets(2));
    expect(find.text('Save'), findsOneWidget);

    // Every Priority option is reachable by its semantic label.
    for (final label in ['None', 'Low', 'Medium', 'High', 'Urgent']) {
      expect(find.text(label), findsOneWidget);
    }

    await tester.disposeTictac(harness);
  });

  testWidgets('URLs are announced as links with their semantic label', (
    tester,
  ) async {
    final harness = TictacHarness();
    final repo = DriftTaskRepository(harness.database, harness.clock);
    final task = await repo.createTask(title: 'Read docs');
    await repo.updateTask(
      id: task.id,
      title: 'Read docs',
      description: 'See https://example.com/guide for details.',
      priority: Priority.none,
    );
    await tester.launchTictac(harness);

    await tester.tap(find.text('Read docs'));
    await tester.pumpAndSettle();

    // The link is exposed to assistive tech as a labeled, tappable link
    // node, not an unlabeled gesture.
    final linkSemantics = find.bySemanticsLabel('https://example.com/guide');
    expect(linkSemantics, findsOneWidget);
    final node = tester.getSemantics(linkSemantics);
    expect(node.flagsCollection.isLink, isTrue);

    await tester.disposeTictac(harness);
  });

  testWidgets('the discard confirmation is announced with its choices', (
    tester,
  ) async {
    final harness = TictacHarness();
    final repo = DriftTaskRepository(harness.database, harness.clock);
    await repo.createTask(title: 'Original');
    await tester.launchTictac(harness);

    await tester.tap(find.text('Original'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Edit'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField).first, 'Changed');
    await tester.pump();
    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();

    expect(find.text('Discard changes?'), findsOneWidget);
    expect(find.text('Keep editing'), findsOneWidget);
    expect(find.text('Discard'), findsOneWidget);

    await tester.disposeTictac(harness);
  });
}
