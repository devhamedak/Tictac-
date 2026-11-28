import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/persistence/app_database.dart';
import '../core/platform/attachment_storage.dart';
import '../core/platform/clock.dart';
import '../core/platform/image_picker_gateway.dart';
import '../core/platform/permission_gateway.dart';
import '../core/platform/reminder_scheduler.dart';
import '../core/platform/url_launcher_gateway.dart';
import '../features/tasks/data/task_repository.dart';
import '../features/tasks/domain/task.dart';

/// The composition root overrides every provider below. Production wires
/// Android implementations; tests wire in-memory SQLite and fakes.
final appDatabaseProvider = Provider<AppDatabase>(
  (_) => throw UnimplementedError('Override at the composition root.'),
);

final clockProvider = Provider<Clock>(
  (_) => throw UnimplementedError('Override at the composition root.'),
);

final reminderSchedulerProvider = Provider<ReminderScheduler>(
  (_) => throw UnimplementedError('Override at the composition root.'),
);

final imagePickerProvider = Provider<ImagePickerGateway>(
  (_) => throw UnimplementedError('Override at the composition root.'),
);

final permissionGatewayProvider = Provider<PermissionGateway>(
  (_) => throw UnimplementedError('Override at the composition root.'),
);

final attachmentStorageProvider = Provider<AttachmentStorage>(
  (_) => throw UnimplementedError('Override at the composition root.'),
);

final urlLauncherProvider = Provider<UrlLauncherGateway>(
  (_) => throw UnimplementedError('Override at the composition root.'),
);

final taskRepositoryProvider = Provider<TaskRepository>(
  (ref) => DriftTaskRepository(
    ref.watch(appDatabaseProvider),
    ref.watch(clockProvider),
  ),
);

/// Active Tasks in Inbox (no Category).
final inboxTasksProvider = StreamProvider<List<Task>>(
  (ref) => ref.watch(taskRepositoryProvider).watchInboxTasks(),
);

/// All Active Tasks regardless of Category.
final activeTasksProvider = StreamProvider<List<Task>>(
  (ref) => ref.watch(taskRepositoryProvider).watchActiveTasks(),
);

/// A single Task, or null when it no longer exists.
final taskProvider = StreamProvider.family<Task?, int>(
  (ref, id) => ref.watch(taskRepositoryProvider).watchTask(id),
);
