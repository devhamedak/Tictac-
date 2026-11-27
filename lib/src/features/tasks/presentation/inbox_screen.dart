import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/providers.dart';
import '../../../app/settings_entry.dart';
import 'task_list.dart';

/// The Inbox: Active Tasks without a Category. This is where the app opens
/// on first launch.
class InboxScreen extends ConsumerWidget {
  const InboxScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Inbox'),
        actions: const [SettingsAction()],
      ),
      body: TaskListView(
        tasks: ref.watch(inboxTasksProvider),
        emptyState: const EmptyState(
          icon: Icons.inbox_outlined,
          title: 'Your Inbox is empty',
          message: 'Tap Add Task to capture what’s on your mind.',
        ),
      ),
    );
  }
}
