import 'package:material_ui/material_ui.dart';

import '../domain/task.dart';
import 'priority_badge.dart';

/// The shared Priority control used by quick-add and the full editor:
/// every option shows a label and an icon/shape cue in addition to color,
/// and None remains the quiet default.
class PrioritySelector extends StatelessWidget {
  const PrioritySelector({
    super.key,
    required this.selected,
    required this.onSelected,
  });

  final Priority selected;
  final ValueChanged<Priority> onSelected;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final priority in Priority.values)
          ChoiceChip(
            selected: priority == selected,
            onSelected: (_) => onSelected(priority),
            avatar: Icon(priority.icon, size: 18, color: priority.color),
            label: Text(priority.label),
          ),
      ],
    );
  }
}
