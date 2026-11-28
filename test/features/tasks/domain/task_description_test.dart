import 'package:flutter_test/flutter_test.dart';
import 'package:tictac/src/features/tasks/domain/task_description.dart';

void main() {
  group('TaskDescription', () {
    test('a missing or blank Description is valid and maps to no value', () {
      expect(TaskDescription.parse(''), isA<ValidDescription>());
      expect((TaskDescription.parse('') as ValidDescription).value, isNull);
      expect(
        (TaskDescription.parse('   \n  ') as ValidDescription).value,
        isNull,
      );
    });

    test('multiline plain text is valid and preserved as entered', () {
      const raw = 'First line\nSecond line\n\nhttps://example.com';
      final result = TaskDescription.parse(raw);
      expect(result, isA<ValidDescription>());
      expect((result as ValidDescription).value, raw);
    });

    test('a Description at the 5,000-character bound is valid', () {
      final result = TaskDescription.parse('a' * TaskDescription.maxLength);
      expect(result, isA<ValidDescription>());
    });

    test('a Description over 5,000 characters is rejected, never '
        'silently truncated', () {
      final result = TaskDescription.parse(
        'a' * (TaskDescription.maxLength + 1),
      );
      expect(result, isA<DescriptionTooLong>());
    });
  });
}
