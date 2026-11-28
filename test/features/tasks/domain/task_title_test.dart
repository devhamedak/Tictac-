import 'package:flutter_test/flutter_test.dart';
import 'package:tictac/src/features/tasks/domain/task_title.dart';

void main() {
  group('TaskTitle', () {
    test('trims surrounding whitespace', () {
      final result = TaskTitle.parse('  Buy milk  ');
      expect(result, isA<ValidTaskTitle>());
      expect((result as ValidTaskTitle).value, 'Buy milk');
    });

    test('rejects blank input', () {
      expect(TaskTitle.parse(''), isA<BlankTaskTitle>());
      expect(TaskTitle.parse('   \n\t '), isA<BlankTaskTitle>());
    });

    test('accepts exactly 200 characters after trimming', () {
      final title = 'a' * 200;
      expect(TaskTitle.parse(title), isA<ValidTaskTitle>());
      expect(TaskTitle.parse('  $title  '), isA<ValidTaskTitle>());
    });

    test('rejects over 200 characters after trimming', () {
      expect(TaskTitle.parse('a' * 201), isA<TitleTooLong>());
    });

    test('rejects titles containing line breaks (single-line rule)', () {
      expect(TaskTitle.parse('one\ntwo'), isA<MultiLineTitle>());
      expect(TaskTitle.parse('one\rtwo'), isA<MultiLineTitle>());
      expect(TaskTitle.parse('one\r\ntwo'), isA<MultiLineTitle>());
    });

    test('counts characters as the user perceives them', () {
      // 200 emoji extended grapheme clusters must be accepted.
      final title = List.filled(200, '👍').join();
      expect(TaskTitle.parse(title), isA<ValidTaskTitle>());
      final tooLong = List.filled(201, '👍').join();
      expect(TaskTitle.parse(tooLong), isA<TitleTooLong>());
    });
  });
}
