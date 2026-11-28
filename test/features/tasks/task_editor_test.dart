import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tictac/src/app/providers.dart';
import 'package:tictac/src/features/tasks/data/task_repository.dart';
import 'package:tictac/src/features/tasks/domain/task.dart';

import '../../harness/tictac_harness.dart';

/// A repository whose writes fail, wired through the composition root to
/// exercise persistence-failure behavior without a real broken disk.
class _FailingUpdateRepository implements TaskRepository {
  _FailingUpdateRepository(this._inner);

  final TaskRepository _inner;

  @override
  Stream<List<Task>> watchInboxTasks() => _inner.watchInboxTasks();

  @override
  Stream<List<Task>> watchActiveTasks() => _inner.watchActiveTasks();

  @override
  Stream<Task?> watchTask(int id) => _inner.watchTask(id);

  @override
  Future<Task> createTask({
    required String title,
    Priority priority = Priority.none,
  }) => _inner.createTask(title: title, priority: priority);

  @override
  Future<Task> updateTask({
    required int id,
    required String title,
    String? description,
    required Priority priority,
  }) => throw Exception('storage unavailable');
}

TextEditingController _controllerOf(WidgetTester tester, int index) =>
    tester.widget<TextField>(find.byType(TextField).at(index)).controller!;

void main() {
  testWidgets('Save commits edited title, Description, and Priority as one '
      'operation and returns to updated read-only details', (tester) async {
    final harness = TictacHarness();
    final repo = DriftTaskRepository(harness.database, harness.clock);
    await repo.createTask(title: 'Original');
    await tester.launchTictac(harness);

    await tester.tap(find.text('Original'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Edit'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField).first, 'Edited title');
    await tester.enterText(
      find.byType(TextField).last,
      'Notes\nhttps://example.com',
    );
    await tester.tap(find.text('High'));
    await tester.pump();

    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    // Back on read-only details with all three values updated at once.
    expect(find.text('Edited title'), findsOneWidget);
    expect(find.textContaining('https://example.com'), findsOneWidget);
    expect(find.text('High'), findsOneWidget);
    expect(find.byTooltip('Edit'), findsOneWidget);
    expect(find.byType(TextField), findsNothing);

    // The edit survives app recreation.
    await tester.restartTictac(harness);
    await tester.tap(find.text('Edited title'));
    await tester.pumpAndSettle();
    expect(find.text('High'), findsOneWidget);
    expect(find.textContaining('https://example.com'), findsOneWidget);

    await tester.disposeTictac(harness);
  });

  testWidgets('validation failures keep the entered values in the editor '
      'and leave the saved Task untouched', (tester) async {
    final harness = TictacHarness();
    final repo = DriftTaskRepository(harness.database, harness.clock);
    await repo.createTask(title: 'Stable');
    await tester.launchTictac(harness);

    await tester.tap(find.text('Stable'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Edit'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField).first, '   ');
    await tester.enterText(find.byType(TextField).last, 'My notes');
    await tester.tap(find.text('Save'));
    await tester.pump();

    // The editor is still open with the invalid title and the Description
    // preserved.
    expect(find.text('Enter a title.'), findsOneWidget);
    expect(find.text('Save'), findsOneWidget);
    expect(_controllerOf(tester, 1).text, 'My notes');

    // An over-length Description is rejected without truncation.
    await tester.enterText(find.byType(TextField).first, 'Fine title');
    await tester.enterText(find.byType(TextField).last, 'a' * 5001);
    await tester.tap(find.text('Save'));
    await tester.pump();
    expect(
      find.text('Descriptions can be at most 5000 characters.'),
      findsOneWidget,
    );
    expect(_controllerOf(tester, 1).text, 'a' * 5001);

    // Discard the edit and restart: the saved Task is unchanged.
    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Discard'));
    await tester.pumpAndSettle();
    await tester.restartTictac(harness);
    expect(find.text('Stable'), findsOneWidget);

    await tester.disposeTictac(harness);
  });

  testWidgets('a persistence failure keeps the entered values in the editor '
      'and leaves the saved Task untouched', (tester) async {
    final harness = TictacHarness();
    final repo = DriftTaskRepository(harness.database, harness.clock);
    await repo.createTask(title: 'Stable');

    final failing = _FailingUpdateRepository(
      DriftTaskRepository(harness.database, harness.clock),
    );
    await tester.launchTictac(
      harness,
      overrides: [taskRepositoryProvider.overrideWithValue(failing)],
    );

    await tester.tap(find.text('Stable'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Edit'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField).first, 'New title');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    // The failure is surfaced and the entered value is still in the editor.
    expect(
      find.text('Couldn’t save. Your changes are still here — try again.'),
      findsOneWidget,
    );
    expect(_controllerOf(tester, 0).text, 'New title');

    // After recreation with healthy persistence, the Task is unchanged.
    await tester.restartTictac(harness);
    expect(find.text('Stable'), findsOneWidget);

    await tester.disposeTictac(harness);
  });

  testWidgets('leaving a dirty editor asks for confirmation; leaving a clean '
      'editor does not warn', (tester) async {
    final harness = TictacHarness();
    final repo = DriftTaskRepository(harness.database, harness.clock);
    await repo.createTask(title: 'Original');
    await tester.launchTictac(harness);

    await tester.tap(find.text('Original'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Edit'));
    await tester.pumpAndSettle();

    // Dirty: changing the title then leaving asks for confirmation.
    await tester.enterText(find.byType(TextField).first, 'Changed');
    await tester.pump();
    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();
    expect(find.text('Discard changes?'), findsOneWidget);

    // Keep editing stays in the editor with the change intact.
    await tester.tap(find.text('Keep editing'));
    await tester.pumpAndSettle();
    expect(find.text('Save'), findsOneWidget);
    expect(_controllerOf(tester, 0).text, 'Changed');

    // Discard leaves without saving: details still show the original title.
    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Discard'));
    await tester.pumpAndSettle();
    expect(find.text('Original'), findsOneWidget);
    expect(find.text('Changed'), findsNothing);

    // Clean: opening the editor and leaving without changes produces no
    // warning.
    await tester.tap(find.byTooltip('Edit'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();
    expect(find.text('Discard changes?'), findsNothing);
    expect(find.text('Original'), findsOneWidget);

    await tester.disposeTictac(harness);
  });
}
