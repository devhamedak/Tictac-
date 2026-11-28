import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/providers.dart';
import '../domain/task.dart';
import '../domain/task_title.dart';
import 'priority_selector.dart';

/// Opens the quick-add sheet: capture a Task from its title and an optional
/// Priority (None by default). No Due date/time is set implicitly.
Future<void> showQuickAddTaskSheet(
  BuildContext context, {
  AnimationController? transitionAnimationController,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    transitionAnimationController: transitionAnimationController,
    builder: (context) => const QuickAddTaskSheet(),
  );
}

class QuickAddTaskSheet extends ConsumerStatefulWidget {
  const QuickAddTaskSheet({super.key});

  @override
  ConsumerState<QuickAddTaskSheet> createState() => _QuickAddTaskSheetState();
}

class _QuickAddTaskSheetState extends ConsumerState<QuickAddTaskSheet> {
  final _controller = TextEditingController();
  String? _error;
  Priority _priority = Priority.none;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    switch (TaskTitle.parse(_controller.text)) {
      case ValidTaskTitle(:final value):
        await ref
            .read(taskRepositoryProvider)
            .createTask(title: value, priority: _priority);
        if (mounted) Navigator.of(context).pop();
      case BlankTaskTitle():
        setState(() => _error = 'Enter a title.');
      case TitleTooLong():
        setState(
          () => _error =
              'Titles can be at most ${TaskTitle.maxLength} characters.',
        );
      case MultiLineTitle():
        setState(() => _error = 'Titles must be a single line.');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        left: 16,
        right: 16,
        top: 8,
        bottom: 16 + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TextField(
            controller: _controller,
            autofocus: true,
            maxLines: 1,
            textInputAction: TextInputAction.done,
            textCapitalization: TextCapitalization.sentences,
            // No maxLength: over-long input is rejected on submit, never
            // silently truncated.
            decoration: InputDecoration(
              labelText: 'Task title',
              hintText: 'e.g. Buy milk',
              errorText: _error,
              filled: true,
              fillColor: Theme.of(context).colorScheme.surfaceContainerLowest,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            ),
            onChanged: (_) {
              if (_error != null) setState(() => _error = null);
            },
            onSubmitted: (_) => _submit(),
          ),
          const SizedBox(height: 12),
          // Quick capture shares the full editor's Priority behavior: all
          // five values with label and icon cues, None as the quiet default.
          PrioritySelector(
            selected: _priority,
            onSelected: (priority) => setState(() => _priority = priority),
          ),
          const SizedBox(height: 12),
          FilledButton.icon(
            onPressed: _submit,
            icon: const Icon(Icons.add),
            label: const Text('Add'),
          ),
        ],
      ),
    );
  }
}
