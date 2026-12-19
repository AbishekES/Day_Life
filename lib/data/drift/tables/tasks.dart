// lib/data/drift/tables/tasks.dart
// Task table definition - central entity

import 'package:drift/drift.dart';
import 'categories.dart';
import 'recurrence_series.dart';

@DataClassName('TasksData')
class Tasks extends Table {
  TextColumn get id => text().withLength(min: 1, max: 36)();
  TextColumn get ownerId => text().withLength(min: 1, max: 128)();

  TextColumn get title => text().withLength(min: 1, max: 256)();
  TextColumn get description => text().nullable()();
  TextColumn get notes => text().nullable()();
  TextColumn get categoryId => text()
      .nullable()
      .references(Categories, #id, onDelete: KeyAction.setNull)();
  IntColumn get priority => integer().withDefault(Constant(1))();
  IntColumn get status => integer().withDefault(Constant(0))();

  IntColumn get date => integer()();
  IntColumn get startTime => integer().nullable()();
  IntColumn get endTime => integer().nullable()();
  BoolColumn get isAllDay => boolean().withDefault(Constant(false))();
  BoolColumn get isUntimed => boolean().withDefault(Constant(false))();

  TextColumn get recurrenceSeriesId => text()
      .nullable()
      .references(RecurrenceSeries, #id, onDelete: KeyAction.setNull)();
  BoolColumn get recurrenceOverride => boolean().withDefault(Constant(false))();
  IntColumn get originalDate => integer().nullable()();

  IntColumn get createdAt => integer()();
  IntColumn get updatedAt => integer()();
  IntColumn get completedAt => integer().nullable()();
  IntColumn get skippedAt => integer().nullable()();
  IntColumn get rescheduledAt => integer().nullable()();
  IntColumn get archivedAt => integer().nullable()();

  BoolColumn get isArchived => boolean().withDefault(Constant(false))();
  BoolColumn get isDeleted => boolean().withDefault(Constant(false))();

  @override
  Set<Column> get primaryKey => {id};

}