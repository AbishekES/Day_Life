// lib/data/drift/tables/routine_steps.dart
// Routine steps table definition

import 'package:drift/drift.dart';
import 'routines.dart';

@DataClassName('RoutineStepsData')
class RoutineSteps extends Table {
  TextColumn get id => text().withLength(min: 1, max: 36)();
  TextColumn get ownerId => text().withLength(min: 1, max: 128)();
  TextColumn get routineId => text()
      .withLength(min: 1, max: 36)
      .references(Routines, #id, onDelete: KeyAction.cascade)();
  TextColumn get title => text().withLength(min: 1, max: 256)();
  TextColumn get description => text().nullable()();
  IntColumn get estimatedMinutes => integer().withDefault(Constant(0))();
  BoolColumn get isEnabled => boolean().withDefault(Constant(true))();
  IntColumn get sortOrder => integer().withDefault(Constant(0))();

  IntColumn get createdAt => integer()();
  IntColumn get updatedAt => integer()();

  @override
  Set<Column> get primaryKey => {id};

}