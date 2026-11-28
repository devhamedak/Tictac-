import 'package:drift/drift.dart';

@DataClassName('CategoryRow')
class Categories extends Table {
  IntColumn get id => integer().autoIncrement()();

  /// Required, trimmed; unique without regard to case.
  ///
  /// A custom constraint replaces drift's generated nullability clause, so
  /// `NOT NULL` is restated explicitly.
  TextColumn get name =>
      text().customConstraint('NOT NULL UNIQUE COLLATE NOCASE')();

  DateTimeColumn get createdAt => dateTime()();
}
