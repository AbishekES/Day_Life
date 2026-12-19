// lib/data/drift/tables/routine_step_daily_status.dart
// Routine step daily status table definition

import 'package:drift/drift.dart';
import 'routine_steps.dart';

@DataClassName('RoutineStepDailyStatusData')
class RoutineStepDailyStatus extends Table {
  TextColumn get id => text().withLength(min: 1, max: 36)();
  TextColumn get ownerId => text().withLength(min: 1, max: 128)();
  TextColumn get stepId => text()
      .withLength(min: 1, max: 36)
      .references(RoutineSteps, #id, onDelete: KeyAction.cascade)();
  IntColumn get date => integer()();

  IntColumn get status => integer().withDefault(Constant(0))();
  IntColumn get completedAt => integer().nullable()();

  IntColumn get createdAt => integer()();
  IntColumn get updatedAt => integer()();

  @override
  Set<Column> get primaryKey => {id};

  @override
  List<Set<Column>> get uniqueKeys => [
    {stepId, date},
  ];

}