// lib/data/drift/tables/recurrence_exceptions.dart
// Recurrence exceptions (overrides & tombstones)

import 'package:drift/drift.dart';
import 'recurrence_series.dart';
import 'categories.dart';

@DataClassName('RecurrenceExceptionsData')
class RecurrenceExceptions extends Table {
  TextColumn get id => text().withLength(min: 1, max: 36)();
  TextColumn get ownerId => text().withLength(min: 1, max: 128)();
  TextColumn get seriesId => text()
      .withLength(min: 1, max: 36)
      .references(RecurrenceSeries, #id, onDelete: KeyAction.cascade)();
  IntColumn get occurrenceDate => integer()();
  BoolColumn get isDeleted => boolean().withDefault(Constant(false))();

  TextColumn get title => text().nullable()();
  TextColumn get description => text().nullable()();
  TextColumn get notes => text().nullable()();
  TextColumn get categoryId => text()
      .nullable()
      .references(Categories, #id, onDelete: KeyAction.setNull)();
  IntColumn get priority => integer().nullable()();
  IntColumn get startTimeMinutes => integer().nullable()();
  IntColumn get endTimeMinutes => integer().nullable()();
  BoolColumn get isAllDay => boolean().nullable()();

  IntColumn get createdAt => integer()();

  @override
  Set<Column> get primaryKey => {id};

  @override
  List<Set<Column>> get uniqueKeys => [
    {seriesId, occurrenceDate},
  ];

}