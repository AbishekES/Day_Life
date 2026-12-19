// lib/data/drift/tables/routine_daily_status.dart
// Routine daily status table definition

import 'package:drift/drift.dart';
import 'routines.dart';

@DataClassName('RoutineDailyStatusData')
class RoutineDailyStatus extends Table {
  TextColumn get id => text().withLength(min: 1, max: 36)();
  TextColumn get ownerId => text().withLength(min: 1, max: 128)();
  TextColumn get routineId => text()
      .withLength(min: 1, max: 36)
      .references(Routines, #id, onDelete: KeyAction.cascade)();
  IntColumn get date => integer()();

  IntColumn get completedSteps => integer().withDefault(Constant(0))();
  IntColumn get totalActiveSteps => integer().withDefault(Constant(0))();
  IntColumn get skippedSteps => integer().withDefault(Constant(0))();
  IntColumn get completionPct => integer().nullable()();

  IntColumn get createdAt => integer()();
  IntColumn get updatedAt => integer()();

  @override
  Set<Column> get primaryKey => {id};

  @override
  List<Set<Column>> get uniqueKeys => [
    {routineId, date},
  ];

}