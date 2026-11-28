import 'package:drift/drift.dart';

import '../../../core/persistence/app_database.dart';
import '../../../core/platform/clock.dart';
import '../domain/task.dart';
import '../domain/task_description.dart';
import '../domain/task_title.dart';

/// Application boundary for capturing, reading, and editing Tasks.
abstract interface class TaskRepository {
  /// Active Tasks in Inbox (no Category), oldest first.
  Stream<List<Task>> watchInboxTasks();

  /// All Active Tasks regardless of Category, oldest first.
  Stream<List<Task>> watchActiveTasks();

  /// A single Task, or null when it no longer exists.
  Stream<Task?> watchTask(int id);

  /// Captures a Task with a validated [title]. Quick-add sets no Due
  /// date/time implicitly and defaults Priority to None.
  Future<Task> createTask({
    required String title,
    Priority priority = Priority.none,
  });

  /// Commits an edited [title], [description], and [priority] as one
  /// deliberate operation. Invalid input is rejected and the saved Task is
  /// left untouched.
  Future<Task> updateTask({
    required int id,
    required String title,
    String? description,
    required Priority priority,
  });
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
  Stream<Task?> watchTask(int id) {
    final query = _db.select(_db.tasks)..where((t) => t.id.equals(id));
    return query.watchSingleOrNull().map(
      (row) => row == null ? null : _toDomain(row),
    );
  }

  @override
  Future<Task> createTask({
    required String title,
    Priority priority = Priority.none,
  }) async {
    final validTitle = _requireValidTitle(title);

    final now = _clock.now();
    final row = await _db
        .into(_db.tasks)
        .insertReturning(
          TasksCompanion(
            title: Value(validTitle),
            priority: Value(priority),
            createdAt: Value(now),
            updatedAt: Value(now),
          ),
        );
    return _toDomain(row);
  }

  @override
  Future<Task> updateTask({
    required int id,
    required String title,
    String? description,
    required Priority priority,
  }) async {
    final validTitle = _requireValidTitle(title);
    final validDescription = _requireValidDescription(description);

    // One atomic write: the edited values commit together or not at all.
    final count = await (_db.update(_db.tasks)..where((t) => t.id.equals(id)))
        .write(
          TasksCompanion(
            title: Value(validTitle),
            description: Value(validDescription),
            priority: Value(priority),
            updatedAt: Value(_clock.now()),
          ),
        );
    if (count == 0) {
      throw StateError('Task $id no longer exists.');
    }

    final row = await (_db.select(
      _db.tasks,
    )..where((t) => t.id.equals(id))).getSingle();
    return _toDomain(row);
  }

  String _requireValidTitle(String title) {
    return switch (TaskTitle.parse(title)) {
      ValidTaskTitle(:final value) => value,
      _ => throw ArgumentError.value(
        title,
        'title',
        'must be a non-blank title of at most ${TaskTitle.maxLength} '
            'characters',
      ),
    };
  }

  String? _requireValidDescription(String? description) {
    return switch (TaskDescription.parse(description ?? '')) {
      ValidDescription(:final value) => value,
      _ => throw ArgumentError.value(
        description,
        'description',
        'must be at most ${TaskDescription.maxLength} characters',
      ),
    };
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
