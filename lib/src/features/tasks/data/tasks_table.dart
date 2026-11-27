import 'package:drift/drift.dart';

import '../../categories/data/categories_table.dart';
import '../domain/task.dart' show Priority;

/// Persisted Tasks. `dueLocal` stores the user-entered local wall-clock
/// value as `yyyy-MM-ddTHH:mm` so scheduling follows the device's current
/// time zone rather than a fixed instant.
@DataClassName('TaskRow')
class Tasks extends Table {
  IntColumn get id => integer().autoIncrement()();

  /// Required, trimmed, at most 200 characters (validated in domain code).
  TextColumn get title => text()();

  TextColumn get description => text().nullable()();

  /// Local wall-clock Due date/time, e.g. `2026-01-15T09:00`. Null by
  /// default; never set implicitly.
  TextColumn get dueLocal => text().nullable()();

  IntColumn get priority =>
      intEnum<Priority>().withDefault(const Constant(0))();

  /// Null means the Task is in Inbox. Clearing a Category returns its Tasks
  /// to Inbox rather than deleting them.
  IntColumn get categoryId => integer().nullable().references(
    Categories,
    #id,
    onDelete: KeyAction.setNull,
  )();

  BoolColumn get isCompleted => boolean().withDefault(const Constant(false))();

  DateTimeColumn get createdAt => dateTime()();

  DateTimeColumn get completedAt => dateTime().nullable()();

  DateTimeColumn get updatedAt => dateTime()();
}
