// lib/data/drift/tables/routines.dart
// Routines table definition

import 'package:drift/drift.dart';

@DataClassName('RoutinesData')
class Routines extends Table {
  TextColumn get id => text().withLength(min: 1, max: 36)();
  TextColumn get ownerId => text().withLength(min: 1, max: 128)();
  TextColumn get name => text().withLength(min: 1, max: 64)();
  IntColumn get type => integer()();
  IntColumn get color => integer().nullable()();
  TextColumn get icon => text().nullable()();

  IntColumn get startTimeMinutes => integer()();
  IntColumn get endTimeMinutes => integer()();
  IntColumn get weekdaysMask => integer().withDefault(Constant(127))();

  BoolColumn get isEnabled => boolean().withDefault(Constant(true))();
  IntColumn get sortOrder => integer().withDefault(Constant(0))();

  IntColumn get createdAt => integer()();
  IntColumn get updatedAt => integer()();

  @override
  Set<Column> get primaryKey => {id};
}