import 'package:characters/characters.dart';

/// The result of validating raw user input as a Task Description.
sealed class TaskDescriptionResult {
  const TaskDescriptionResult();
}

/// The input is a valid Description; [value] is the text to persist, or
/// null when the Description was absent or blank.
final class ValidDescription extends TaskDescriptionResult {
  const ValidDescription(this.value);

  final String? value;
}

/// The input exceeds [TaskDescription.maxLength] characters.
final class DescriptionTooLong extends TaskDescriptionResult {
  const DescriptionTooLong();
}

/// Validation rules for a Task Description.
///
/// Descriptions are optional multiline plain text and bounded; over-length
/// input is rejected rather than silently truncated.
abstract final class TaskDescription {
  static const int maxLength = 5000;

  static TaskDescriptionResult parse(String raw) {
    if (raw.trim().isEmpty) return const ValidDescription(null);
    if (raw.characters.length > maxLength) return const DescriptionTooLong();
    return ValidDescription(raw);
  }
}
