// lib/data/drift/tables/tags.dart
// Tag table definition

import 'package:drift/drift.dart';

@DataClassName('TagsData')
class Tags extends Table {
  TextColumn get id => text().withLength(min: 1, max: 36)();
  TextColumn get ownerId => text().withLength(min: 1, max: 128)();
  TextColumn get name => text().withLength(min: 1, max: 32)();
  IntColumn get color => integer().nullable()();
  IntColumn get createdAt => integer()();
  IntColumn get updatedAt => integer()();

  @override
  Set<Column> get primaryKey => {id};

  @override
  List<Set<Column>> get uniqueKeys => [
    {ownerId, name},
  ];
}