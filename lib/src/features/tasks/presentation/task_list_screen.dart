import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/settings_entry.dart';
import '../domain/task.dart';
import 'task_list.dart';

/// A primary Task list screen: titled app bar with the Settings entry and a
/// watched list (or its empty state) as the body.
class TaskListScreen extends ConsumerWidget {
  const TaskListScreen({
    super.key,
    required this.title,
    required this.tasksProvider,
    required this.emptyState,
  });

  final String title;
  final StreamProvider<List<Task>> tasksProvider;
  final Widget emptyState;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(title: Text(title), actions: const [SettingsAction()]),
      body: TaskListView(
        tasks: ref.watch(tasksProvider),
        emptyState: emptyState,
      ),
    );
  }
}
