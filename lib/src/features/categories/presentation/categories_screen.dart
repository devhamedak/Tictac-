import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/router.dart';
import '../../../app/settings_entry.dart';

/// The Categories destination. Inbox is the built-in, protected home for
/// uncategorized Tasks; user-created Categories arrive with the category
/// feature.
class CategoriesScreen extends StatelessWidget {
  const CategoriesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Categories'),
        actions: const [SettingsAction()],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: ListTile(
              leading: const Icon(Icons.inbox_outlined),
              title: const Text('Inbox'),
              subtitle: const Text('Uncategorized tasks'),
              minVerticalPadding: 16,
              onTap: () => context.push(AppRoutes.inbox),
            ),
          ),
        ],
      ),
    );
  }
}
