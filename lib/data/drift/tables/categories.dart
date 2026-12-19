// lib/data/drift/tables/categories.dart
// Category table definition

import 'package:drift/drift.dart';

@DataClassName('CategoriesData')
class Categories extends Table {
  TextColumn get id => text().withLength(min: 1, max: 36)();
  TextColumn get ownerId => text().withLength(min: 1, max: 128)();
  TextColumn get name => text().withLength(min: 1, max: 64)();
  IntColumn get color => integer()();
  TextColumn get icon => text().nullable()();
  BoolColumn get isSystem => boolean().withDefault(Constant(false))();
  IntColumn get sortOrder => integer().withDefault(Constant(0))();
  IntColumn get createdAt => integer()();
  IntColumn get updatedAt => integer()();

  @override
  Set<Column> get primaryKey => {id};

  @override
  List<Set<Column>> get uniqueKeys => [
    {ownerId, name},
  ];
}