import 'package:characters/characters.dart';

/// The result of validating raw user input as a Task title.
sealed class TaskTitleResult {
  const TaskTitleResult();
}

/// The input is a valid title; [value] is the trimmed title to persist.
final class ValidTaskTitle extends TaskTitleResult {
  const ValidTaskTitle(this.value);

  final String value;
}

/// The input was empty or only whitespace.
final class BlankTaskTitle extends TaskTitleResult {
  const BlankTaskTitle();
}

/// The trimmed input exceeds [TaskTitle.maxLength] characters.
final class TitleTooLong extends TaskTitleResult {
  const TitleTooLong();
}

/// The input contains a line break; titles are single-line.
final class MultiLineTitle extends TaskTitleResult {
  const MultiLineTitle();
}

/// Validation rules for a Task title.
///
/// Titles are required, single-line, and bounded; input is trimmed before
/// validation and is never silently truncated.
abstract final class TaskTitle {
  static const int maxLength = 200;

  static TaskTitleResult parse(String raw) {
    final trimmed = raw.trim();
    if (trimmed.isEmpty) return const BlankTaskTitle();
    if (trimmed.contains('\n') || trimmed.contains('\r')) {
      return const MultiLineTitle();
    }
    if (trimmed.characters.length > maxLength) return const TitleTooLong();
    return ValidTaskTitle(trimmed);
  }
}
