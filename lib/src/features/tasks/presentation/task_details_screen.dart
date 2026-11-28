import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/providers.dart';
import '../../../app/router.dart';
import '../domain/task.dart';
import 'linkified_text.dart';
import 'priority_badge.dart';
import 'task_list.dart';

/// Read-only details for a single Task. Viewing never changes anything;
/// editing starts only through the explicit Edit action.
class TaskDetailsScreen extends ConsumerWidget {
  const TaskDetailsScreen({super.key, required this.taskId});

  final int taskId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final task = ref.watch(taskProvider(taskId));
    return Scaffold(
      appBar: AppBar(
        title: const Text('Task'),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit_outlined, semanticLabel: 'Edit'),
            tooltip: 'Edit',
            onPressed: () => context.push(AppRoutes.taskEditor(taskId)),
          ),
        ],
      ),
      body: switch (task) {
        AsyncData(:final value) =>
          value == null
              ? const EmptyState(
                  icon: Icons.error_outline,
                  title: 'Task unavailable',
                  message: 'This task is no longer available.',
                )
              : _detailsView(context, value),
        AsyncError(:final error) => Center(
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: Text(
              'Something went wrong while loading this task.\n$error',
              textAlign: TextAlign.center,
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
          ),
        ),
        _ => const Center(child: CircularProgressIndicator()),
      },
    );
  }

  Widget _detailsView(BuildContext context, Task task) {
    final description = task.description;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  task.title,
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                const SizedBox(height: 8),
                PriorityBadge(priority: task.priority),
                if (description != null) ...[
                  const SizedBox(height: 16),
                  const Divider(),
                  const SizedBox(height: 12),
                  LinkifiedText(text: description),
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }
}
