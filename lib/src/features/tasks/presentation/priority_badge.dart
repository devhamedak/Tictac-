import 'package:material_ui/material_ui.dart';

import '../../../app/theme.dart';
import '../domain/task.dart';

/// The display cues for a [Priority]. Every Priority carries a label and a
/// distinct icon/shape in addition to color, so the cue never relies on
/// color perception alone. None is visually quiet; Urgent is emphatic
/// without turning the surrounding interface red.
extension PriorityCues on Priority {
  /// Display name, always visible wherever the Priority is shown.
  String get label => switch (this) {
    Priority.none => 'None',
    Priority.low => 'Low',
    Priority.medium => 'Medium',
    Priority.high => 'High',
    Priority.urgent => 'Urgent',
  };

  /// A distinct shape per Priority, understandable without color.
  IconData get icon => switch (this) {
    Priority.none => Icons.remove,
    Priority.low => Icons.keyboard_arrow_down,
    Priority.medium => Icons.drag_handle,
    Priority.high => Icons.keyboard_arrow_up,
    Priority.urgent => Icons.priority_high,
  };

  Color get color => switch (this) {
    Priority.none => TictacColors.inkSoft,
    Priority.low => TictacColors.inkSoft,
    Priority.medium => TictacColors.orange,
    Priority.high => TictacColors.orangeDeep,
    Priority.urgent => TictacColors.terracotta,
  };
}

/// A compact Priority cue: label plus icon/shape, with color as an extra
/// signal.
class PriorityBadge extends StatelessWidget {
  const PriorityBadge({super.key, required this.priority});

  final Priority priority;

  @override
  Widget build(BuildContext context) {
    final urgent = priority == Priority.urgent;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(priority.icon, size: 18, color: priority.color),
        const SizedBox(width: 4),
        Text(
          priority.label,
          style: Theme.of(context).textTheme.labelLarge?.copyWith(
            color: priority.color,
            fontWeight: urgent ? FontWeight.w800 : FontWeight.w600,
          ),
        ),
      ],
    );
  }
}
