import 'package:go_router/go_router.dart';

import '../features/categories/presentation/categories_screen.dart';
import '../features/settings/presentation/settings_screen.dart';
import '../features/tasks/presentation/inbox_screen.dart';
import '../features/tasks/presentation/tasks_screen.dart';
import '../features/today/presentation/today_screen.dart';
import 'app_shell.dart';

abstract final class AppRoutes {
  static const today = '/today';
  static const tasks = '/tasks';
  static const categories = '/categories';
  static const inbox = '/categories/inbox';
  static const settings = '/settings';
}

GoRouter buildRouter() {
  return GoRouter(
    // First launch opens directly into Inbox.
    initialLocation: AppRoutes.inbox,
    routes: [
      StatefulShellRoute.indexedStack(
        builder: (context, state, shell) => AppShell(shell: shell),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.today,
                builder: (context, state) => const TodayScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.tasks,
                builder: (context, state) => const TasksScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.categories,
                builder: (context, state) => const CategoriesScreen(),
                routes: [
                  GoRoute(
                    path: 'inbox',
                    builder: (context, state) => const InboxScreen(),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
      GoRoute(
        path: AppRoutes.settings,
        builder: (context, state) => const SettingsScreen(),
      ),
    ],
  );
}
