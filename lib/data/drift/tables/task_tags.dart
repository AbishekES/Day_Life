// lib/data/drift/tables/task_tags.dart
// Task-Tag mapping (many-to-many)

import 'package:drift/drift.dart';
import 'tasks.dart';
import 'tags.dart';

@DataClassName('TaskTagsData')
class TaskTags extends Table {
  TextColumn get taskId => text()
      .withLength(min: 1, max: 36)
      .references(Tasks, #id, onDelete: KeyAction.cascade)();
  TextColumn get tagId => text()
      .withLength(min: 1, max: 36)
      .references(Tags, #id, onDelete: KeyAction.cascade)();
  TextColumn get ownerId => text().withLength(min: 1, max: 128)();

  @override
  Set<Column> get primaryKey => {taskId, tagId};

}