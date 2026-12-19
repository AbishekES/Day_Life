// lib/data/drift/tables/task_history.dart
// Task history table definition (audit log)

import 'package:drift/drift.dart';
import 'tasks.dart';

@DataClassName('TaskHistoryData')
class TaskHistory extends Table {
  TextColumn get id => text().withLength(min: 1, max: 36)();
  TextColumn get ownerId => text().withLength(min: 1, max: 128)();
  TextColumn get taskId => text()
      .withLength(min: 1, max: 36)
      .references(Tasks, #id, onDelete: KeyAction.cascade)();
  IntColumn get fromStatus => integer().nullable()();
  IntColumn get toStatus => integer()();
  IntColumn get changedAt => integer()();
  TextColumn get metadata => text().nullable()();

  IntColumn get createdAt => integer()();

  @override
  Set<Column> get primaryKey => {id};

}