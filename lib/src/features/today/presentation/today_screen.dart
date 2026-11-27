import 'package:material_ui/material_ui.dart';

import '../../../app/settings_entry.dart';
import '../../tasks/presentation/task_list.dart';

/// The Today destination. Date-based grouping (Overdue, Due today,
/// Upcoming) arrives with the Due date/time feature; quick-add never sets a
/// Due value implicitly, so for now there is nothing dated.
class TodayScreen extends StatelessWidget {
  const TodayScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Today'),
        actions: const [SettingsAction()],
      ),
      body: const EmptyState(
        icon: Icons.wb_sunny_outlined,
        title: 'Nothing due today',
        message: 'Tasks you schedule will show up here.',
      ),
    );
  }
}
