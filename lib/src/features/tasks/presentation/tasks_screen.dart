import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/providers.dart';
import '../../../app/settings_entry.dart';
import 'task_list.dart';

/// The Tasks destination: all Active Tasks. A Completed view arrives with
/// the task-lifecycle feature.
class TasksScreen extends ConsumerWidget {
  const TasksScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Tasks'),
        actions: const [SettingsAction()],
      ),
      body: TaskListView(
        tasks: ref.watch(activeTasksProvider),
        emptyState: const EmptyState(
          icon: Icons.checklist,
          title: 'No tasks yet',
          message: 'Tap Add Task to capture your first task.',
        ),
      ),
    );
  }
}
