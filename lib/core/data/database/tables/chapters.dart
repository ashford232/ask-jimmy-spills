
import 'package:ask_jimmy/core/data/database/tables/books.dart';
import 'package:drift/drift.dart';

class Chapters extends Table {
  // Identification
  TextColumn get id => text()();
  TextColumn get bookId => text().references(
        Books,
        #id,
        onDelete: KeyAction.cascade,
      )();

  // Chapter details
  TextColumn get title => text()();
  TextColumn get content => text().withDefault(const Constant(''))();

  // Ordering
  IntColumn get position => integer()();

  // Status
  TextColumn get status =>
      text().withDefault(const Constant('draft'))();

  // Timestamps
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}
