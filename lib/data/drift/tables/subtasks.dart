// lib/data/drift/tables/subtasks.dart
// Subtask table definition

import 'package:drift/drift.dart';
import 'tasks.dart';

@DataClassName('SubtasksData')
class Subtasks extends Table {
  TextColumn get id => text().withLength(min: 1, max: 36)();
  TextColumn get ownerId => text().withLength(min: 1, max: 128)();
  TextColumn get taskId => text()
      .withLength(min: 1, max: 36)
      .references(Tasks, #id, onDelete: KeyAction.cascade)();
  TextColumn get title => text().withLength(min: 1, max: 256)();
  BoolColumn get isCompleted => boolean().withDefault(Constant(false))();
  IntColumn get sortOrder => integer().withDefault(Constant(0))();
  IntColumn get createdAt => integer()();
  IntColumn get updatedAt => integer()();
  IntColumn get completedAt => integer().nullable()();

  @override
  Set<Column> get primaryKey => {id};

}