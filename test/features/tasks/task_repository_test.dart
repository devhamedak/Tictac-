import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tictac/src/core/persistence/app_database.dart';
import 'package:tictac/src/core/platform/clock.dart';
import 'package:tictac/src/features/tasks/data/task_repository.dart';
import 'package:tictac/src/features/tasks/domain/task.dart';

void main() {
  test(
    'createTask enforces title validation at the persistence boundary',
    () async {
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      final repo = DriftTaskRepository(db, const SystemClock());

      // Blank and over-length titles are rejected, never silently persisted.
      await expectLater(repo.createTask(title: '   '), throwsArgumentError);
      await expectLater(repo.createTask(title: 'a' * 201), throwsArgumentError);
      await expectLater(repo.createTask(title: 'a\nb'), throwsArgumentError);

      // Valid titles are trimmed before persistence.
      final task = await repo.createTask(title: '  Buy milk  ');
      expect(task.title, 'Buy milk');
    },
  );

  test('createTask defaults to Priority none and persists an explicit '
      'Priority', () async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    final repo = DriftTaskRepository(db, const SystemClock());

    final quiet = await repo.createTask(title: 'Quiet');
    expect(quiet.priority, Priority.none);

    final loud = await repo.createTask(
      title: 'Loud',
      priority: Priority.urgent,
    );
    expect(loud.priority, Priority.urgent);
  });

  group('updateTask', () {
    test('commits title, Description, and Priority as one operation', () async {
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      final repo = DriftTaskRepository(db, const SystemClock());

      final task = await repo.createTask(title: 'Original');
      final updated = await repo.updateTask(
        id: task.id,
        title: '  Edited  ',
        description: 'Line one\nhttps://example.com',
        priority: Priority.high,
      );

      expect(updated.title, 'Edited');
      expect(updated.description, 'Line one\nhttps://example.com');
      expect(updated.priority, Priority.high);

      // A blank Description clears the stored value.
      final cleared = await repo.updateTask(
        id: task.id,
        title: 'Edited',
        description: null,
        priority: Priority.low,
      );
      expect(cleared.description, isNull);
    });

    test('rejects invalid input without touching the saved Task', () async {
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      final repo = DriftTaskRepository(db, const SystemClock());

      final task = await repo.createTask(title: 'Keep me');

      await expectLater(
        repo.updateTask(id: task.id, title: '  ', priority: Priority.none),
        throwsArgumentError,
      );
      await expectLater(
        repo.updateTask(id: task.id, title: 'a' * 201, priority: Priority.none),
        throwsArgumentError,
      );
      await expectLater(
        repo.updateTask(
          id: task.id,
          title: 'Fine',
          description: 'a' * 5001,
          priority: Priority.none,
        ),
        throwsArgumentError,
      );

      // The saved Task is untouched by every rejected edit.
      final saved = await repo.watchTask(task.id).first;
      expect(saved!.title, 'Keep me');
      expect(saved.description, isNull);
      expect(saved.priority, Priority.none);
    });

    test('watchTask streams a single Task and reflects updates', () async {
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      final repo = DriftTaskRepository(db, const SystemClock());

      final task = await repo.createTask(title: 'Watch me');
      final watched = repo.watchTask(task.id);
      expect((await watched.first)!.title, 'Watch me');

      await repo.updateTask(
        id: task.id,
        title: 'Watched',
        priority: Priority.medium,
      );
      expect((await watched.first)!.title, 'Watched');
    });
  });
}
