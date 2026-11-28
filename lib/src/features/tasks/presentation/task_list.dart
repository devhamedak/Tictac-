import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/router.dart';
import '../domain/task.dart';
import 'priority_badge.dart';

/// A titled empty state with a helpful hint.
class EmptyState extends StatelessWidget {
  const EmptyState({
    super.key,
    required this.icon,
    required this.title,
    required this.message,
  });

  final IconData icon;
  final String title;
  final String message;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Decorative only; the title and message carry the meaning.
            ExcludeSemantics(
              child: Icon(icon, size: 64, color: theme.colorScheme.primary),
            ),
            const SizedBox(height: 16),
            Text(
              title,
              style: theme.textTheme.titleLarge,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              message,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

/// A read-only Task row in a list. Tapping opens the Task's details;
/// Priority cues appear beside every Priority other than the quiet None.
class TaskListTile extends StatelessWidget {
  const TaskListTile({super.key, required this.task});

  final Task task;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () => context.push(AppRoutes.taskDetails(task.id)),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  task.title,
                  style: Theme.of(context).textTheme.bodyLarge,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              if (task.priority != Priority.none) ...[
                const SizedBox(width: 12),
                PriorityBadge(priority: task.priority),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// Watches [tasks] and renders the list or [emptyState].
class TaskListView extends ConsumerWidget {
  const TaskListView({
    super.key,
    required this.tasks,
    required this.emptyState,
  });

  final AsyncValue<List<Task>> tasks;
  final Widget emptyState;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return switch (tasks) {
      AsyncData(:final value) =>
        value.isEmpty
            ? emptyState
            : ListView.separated(
                padding: const EdgeInsets.all(16),
                itemCount: value.length,
                separatorBuilder: (_, _) => const SizedBox(height: 8),
                itemBuilder: (context, index) =>
                    TaskListTile(task: value[index]),
              ),
      AsyncError(:final error) => Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Text(
            'Something went wrong while loading your tasks.\n$error',
            textAlign: TextAlign.center,
            style: TextStyle(color: Theme.of(context).colorScheme.error),
          ),
        ),
      ),
      _ => const Center(child: CircularProgressIndicator()),
    };
  }
}
