import 'package:drift/drift.dart';

import '../../../core/persistence/app_database.dart';
import '../../../core/platform/clock.dart';
import '../domain/task.dart';
import '../domain/task_title.dart';

/// Application boundary for capturing and reading Tasks.
abstract interface class TaskRepository {
  /// Active Tasks in Inbox (no Category), oldest first.
  Stream<List<Task>> watchInboxTasks();

  /// All Active Tasks regardless of Category, oldest first.
  Stream<List<Task>> watchActiveTasks();

  /// Captures a Task with a validated [title]. Quick-add sets no Due
  /// date/time implicitly and defaults Priority to None.
  Future<Task> createTask({required String title});
}

final class DriftTaskRepository implements TaskRepository {
  DriftTaskRepository(this._db, this._clock);

  final AppDatabase _db;
  final Clock _clock;

  @override
  Stream<List<Task>> watchInboxTasks() {
    final query = _db.select(_db.tasks)
      ..where((t) => t.isCompleted.equals(false) & t.categoryId.isNull())
      ..orderBy([(t) => OrderingTerm.asc(t.createdAt)]);
    return query.watch().map((rows) => rows.map(_toDomain).toList());
  }

  @override
  Stream<List<Task>> watchActiveTasks() {
    final query = _db.select(_db.tasks)
      ..where((t) => t.isCompleted.equals(false))
      ..orderBy([(t) => OrderingTerm.asc(t.createdAt)]);
    return query.watch().map((rows) => rows.map(_toDomain).toList());
  }

  @override
  Future<Task> createTask({required String title}) async {
    final result = TaskTitle.parse(title);
    if (result is! ValidTaskTitle) {
      throw ArgumentError.value(
        title,
        'title',
        'must be a non-blank title of at most ${TaskTitle.maxLength} '
            'characters',
      );
    }

    final now = _clock.now();
    final row = await _db
        .into(_db.tasks)
        .insertReturning(
          TasksCompanion(
            title: Value(result.value),
            createdAt: Value(now),
            updatedAt: Value(now),
          ),
        );
    return _toDomain(row);
  }

  Task _toDomain(TaskRow row) => Task(
    id: row.id,
    title: row.title,
    description: row.description,
    due: row.dueLocal == null ? null : LocalDueDateTime.parse(row.dueLocal!),
    priority: row.priority,
    categoryId: row.categoryId,
    isCompleted: row.isCompleted,
    createdAt: row.createdAt,
    completedAt: row.completedAt,
  );
}
