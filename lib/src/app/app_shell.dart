import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../features/tasks/presentation/quick_add_task_sheet.dart';

/// The app shell: bottom navigation across Today, Tasks, and Categories,
/// with the prominent Add Task action on every primary screen.
class AppShell extends StatelessWidget {
  const AppShell({super.key, required this.shell});

  final StatefulNavigationShell shell;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: shell,
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => showQuickAddTaskSheet(context),
        tooltip: 'Add Task',
        icon: const Icon(Icons.add),
        label: const Text('Add Task'),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: shell.currentIndex,
        // Tapping a destination always lands on that section's root, so
        // Categories shows the list even though the app opens in Inbox.
        onDestinationSelected: (index) =>
            shell.goBranch(index, initialLocation: true),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.wb_sunny_outlined),
            selectedIcon: Icon(Icons.wb_sunny),
            label: 'Today',
          ),
          NavigationDestination(
            icon: Icon(Icons.checklist_outlined),
            selectedIcon: Icon(Icons.checklist),
            label: 'Tasks',
          ),
          NavigationDestination(
            icon: Icon(Icons.label_outline),
            selectedIcon: Icon(Icons.label),
            label: 'Categories',
          ),
        ],
      ),
    );
  }
}
