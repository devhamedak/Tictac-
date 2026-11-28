import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/providers.dart';
import '../domain/task.dart';
import '../domain/task_description.dart';
import '../domain/task_title.dart';
import 'priority_selector.dart';

/// The full editor for an existing Task: title, Description, and Priority.
/// Changes commit only through the explicit Save action; leaving with
/// unsaved edits asks for confirmation first.
class TaskEditorScreen extends ConsumerStatefulWidget {
  const TaskEditorScreen({super.key, required this.taskId});

  final int taskId;

  @override
  ConsumerState<TaskEditorScreen> createState() => _TaskEditorScreenState();
}

class _TaskEditorScreenState extends ConsumerState<TaskEditorScreen> {
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  Priority _priority = Priority.none;

  String? _titleError;
  String? _descriptionError;
  bool _loaded = false;
  bool _saving = false;
  bool _dirty = false;
  bool _discardConfirmed = false;

  // Snapshot of the values as loaded/last saved, so a "dirty" editor is
  // detected exactly and a clean editor never raises a false warning.
  String _originalTitle = '';
  String _originalDescription = '';
  Priority _originalPriority = Priority.none;

  @override
  void initState() {
    super.initState();
    _titleController.addListener(_markDirty);
    _descriptionController.addListener(_markDirty);
  }

  /// Fills the form from the first delivered Task snapshot. The editor
  /// edits that snapshot; the details screen reflects updates live.
  void _initialize(Task task) {
    _originalTitle = task.title;
    _originalDescription = task.description ?? '';
    _originalPriority = task.priority;
    _titleController.text = _originalTitle;
    _descriptionController.text = _originalDescription;
    _priority = _originalPriority;
    _loaded = true;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  void _markDirty() {
    final dirty =
        _titleController.text != _originalTitle ||
        _descriptionController.text != _originalDescription ||
        _priority != _originalPriority;
    if (dirty != _dirty) setState(() => _dirty = dirty);
  }

  bool _validate() {
    final titleError = switch (TaskTitle.parse(_titleController.text)) {
      BlankTaskTitle() => 'Enter a title.',
      TitleTooLong() =>
        'Titles can be at most ${TaskTitle.maxLength} characters.',
      MultiLineTitle() => 'Titles must be a single line.',
      ValidTaskTitle() => null,
    };
    final descriptionError =
        TaskDescription.parse(_descriptionController.text) is DescriptionTooLong
        ? 'Descriptions can be at most ${TaskDescription.maxLength} characters.'
        : null;
    setState(() {
      _titleError = titleError;
      _descriptionError = descriptionError;
    });
    return titleError == null && descriptionError == null;
  }

  Future<void> _save() async {
    if (!_validate()) return;
    setState(() => _saving = true);
    try {
      await ref
          .read(taskRepositoryProvider)
          .updateTask(
            id: widget.taskId,
            title: _titleController.text,
            description: _descriptionController.text,
            priority: _priority,
          );
      if (!mounted) return;
      // The save is committed; returning to details is no longer "leaving
      // dirty state", so no discard confirmation is raised.
      setState(() {
        _saving = false;
        _discardConfirmed = true;
      });
      context.pop();
    } catch (_) {
      if (!mounted) return;
      // Entered values stay in the editor and the saved Task is untouched.
      setState(() => _saving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Couldn’t save. Your changes are still here — try again.',
          ),
        ),
      );
    }
  }

  Future<void> _confirmDiscard() async {
    final discard = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Discard changes?'),
        content: const Text('Your edits haven’t been saved yet.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Keep editing'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Discard'),
          ),
        ],
      ),
    );
    if (discard == true && mounted) {
      setState(() => _discardConfirmed = true);
      context.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final taskAsync = ref.watch(taskProvider(widget.taskId));
    if (!_loaded && taskAsync is AsyncData<Task?>) {
      final task = taskAsync.value;
      if (task != null) _initialize(task);
    }

    InputDecoration fieldDecoration(String label, String? error) =>
        InputDecoration(
          labelText: label,
          errorText: error,
          filled: true,
          fillColor: Theme.of(context).colorScheme.surfaceContainerLowest,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
        );

    return PopScope(
      // A clean editor (or a confirmed discard) pops straight away; a dirty
      // editor asks first.
      canPop: !_dirty || _discardConfirmed,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _confirmDiscard();
      },
      child: Scaffold(
        appBar: AppBar(title: const Text('Edit Task')),
        body: !_loaded
            ? const Center(child: CircularProgressIndicator())
            : ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  TextField(
                    controller: _titleController,
                    maxLines: 1,
                    textCapitalization: TextCapitalization.sentences,
                    // No maxLength: over-long input is rejected on save,
                    // never silently truncated.
                    decoration: fieldDecoration('Title', _titleError),
                    onChanged: (_) {
                      if (_titleError != null) {
                        setState(() => _titleError = null);
                      }
                    },
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: _descriptionController,
                    minLines: 3,
                    maxLines: null,
                    textCapitalization: TextCapitalization.sentences,
                    decoration: fieldDecoration(
                      'Description',
                      _descriptionError,
                    ),
                    onChanged: (_) {
                      if (_descriptionError != null) {
                        setState(() => _descriptionError = null);
                      }
                    },
                  ),
                  const SizedBox(height: 20),
                  Text(
                    'Priority',
                    style: Theme.of(context).textTheme.titleSmall,
                  ),
                  const SizedBox(height: 8),
                  PrioritySelector(
                    selected: _priority,
                    onSelected: (priority) {
                      setState(() => _priority = priority);
                      _markDirty();
                    },
                  ),
                  const SizedBox(height: 24),
                  FilledButton.icon(
                    onPressed: _saving ? null : _save,
                    icon: const Icon(Icons.check),
                    label: const Text('Save'),
                  ),
                ],
              ),
      ),
    );
  }
}
