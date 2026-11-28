import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../features/tasks/presentation/quick_add_task_sheet.dart';

/// The app shell: bottom navigation across Today, Tasks, and Categories,
/// with the prominent Add Task action on every primary screen.
class AppShell extends StatefulWidget {
  const AppShell({super.key, required this.shell});

  final StatefulNavigationShell shell;

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell>
    with SingleTickerProviderStateMixin {
  Future<void> _addTask() async {
    // Reduced-motion preference: the sheet appears and dismisses instantly.
    final reducedMotion = MediaQuery.of(context).disableAnimations;
    final controller = reducedMotion
        ? AnimationController(
            vsync: this,
            duration: Duration.zero,
            reverseDuration: Duration.zero,
          )
        : null;
    await showQuickAddTaskSheet(
      context,
      transitionAnimationController: controller,
    );
    controller?.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: widget.shell,
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _addTask,
        tooltip: 'Add Task',
        icon: const Icon(Icons.add),
        label: const Text('Add Task'),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: widget.shell.currentIndex,
        // Tapping a destination always lands on that section's root, so
        // Categories shows the list even though the app opens in Inbox.
        onDestinationSelected: (index) =>
            widget.shell.goBranch(index, initialLocation: true),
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
