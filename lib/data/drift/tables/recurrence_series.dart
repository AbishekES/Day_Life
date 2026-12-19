// lib/data/drift/tables/recurrence_series.dart
// Recurrence series table definition

import 'package:drift/drift.dart';
import 'categories.dart';

@DataClassName('RecurrenceSeriesData')
class RecurrenceSeries extends Table {
  TextColumn get id => text().withLength(min: 1, max: 36)();
  TextColumn get ownerId => text().withLength(min: 1, max: 128)();

  IntColumn get frequency => integer()();
  IntColumn get interval => integer().withDefault(Constant(1))();
  IntColumn get weekdaysMask => integer().nullable()();
  IntColumn get monthDay => integer().nullable()();
  IntColumn get monthWeek => integer().nullable()();
  IntColumn get monthWeekday => integer().nullable()();

  IntColumn get startDate => integer()();
  IntColumn get endDate => integer().nullable()();
  IntColumn get occurrenceCount => integer().nullable()();

  IntColumn get startTimeMinutes => integer().nullable()();
  IntColumn get endTimeMinutes => integer().nullable()();
  BoolColumn get isAllDay => boolean().withDefault(Constant(false))();

  TextColumn get title => text().withLength(min: 1, max: 256)();
  TextColumn get description => text().nullable()();
  TextColumn get notes => text().nullable()();
  TextColumn get categoryId => text()
      .nullable()
      .references(Categories, #id, onDelete: KeyAction.setNull)();
  IntColumn get priority => integer().withDefault(Constant(1))();

  IntColumn get createdAt => integer()();
  IntColumn get updatedAt => integer()();

  @override
  Set<Column> get primaryKey => {id};

}