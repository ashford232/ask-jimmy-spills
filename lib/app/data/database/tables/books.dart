import 'dart:convert';

import 'package:drift/drift.dart';

class Books extends Table {
  // Identification
  TextColumn get id => text()();
  TextColumn get uid => text()();

  // Story details
  TextColumn get title => text()();
  TextColumn get subtitle => text().nullable()();
  TextColumn get synopsis => text().nullable()();
  TextColumn get cover => text().nullable()();

  // Classification
  TextColumn get primaryGenre => text().nullable()();
  TextColumn get genres => text().map(const StringListConverter())();
  TextColumn get tags => text().map(const StringListConverter())();
  TextColumn get ageRating => text().nullable()();
  TextColumn get contentWarnings => text().map(const StringListConverter())();
  TextColumn get language => text()();

  // Publishing
  TextColumn get status => text().withDefault(const Constant('draft'))();

  // Timestamps
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();
  DateTimeColumn get publishedAt => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

// Converts a Dart List<String> to and from JSON text.
class StringListConverter extends TypeConverter<List<String>, String> {
  const StringListConverter();

  @override
  List<String> fromSql(String fromDb) {
    return (jsonDecode(fromDb) as List).cast<String>();
  }

  @override
  String toSql(List<String> value) {
    return jsonEncode(value);
  }
}
