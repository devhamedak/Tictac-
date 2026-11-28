import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tictac/src/core/persistence/app_database.dart';
import 'package:tictac/src/core/platform/clock.dart';
import 'package:tictac/src/features/tasks/data/task_repository.dart';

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
}
