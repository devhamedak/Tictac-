import 'package:drift/drift.dart';

@DataClassName('CategoryRow')
class Categories extends Table {
  IntColumn get id => integer().autoIncrement()();

  /// Required, trimmed; unique without regard to case.
  TextColumn get name => text().customConstraint('UNIQUE COLLATE NOCASE')();

  DateTimeColumn get createdAt => dateTime()();
}
