import 'package:drift/drift.dart';

import '../../features/categories/data/categories_table.dart';
import '../../features/tasks/data/tasks_table.dart';
import '../../features/tasks/domain/task.dart' show Priority;

part 'app_database.g.dart';

/// Tictac's local SQL database.
///
/// Schema is versioned from the initial release and migrations must preserve
/// user data: a failed migration or open must surface as an error, never as
/// a silently cleared database.
@DriftDatabase(tables: [Tasks, Categories])
class AppDatabase extends _$AppDatabase {
  AppDatabase(super.executor);

  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (migrator) => migrator.createAll(),
    onUpgrade: (migrator, from, to) async {
      // Versioned migrations land here as the schema evolves. Never respond
      // to an unexpected version by deleting user data.
      throw StateError('No migration path from schema v$from to v$to.');
    },
  );
}
