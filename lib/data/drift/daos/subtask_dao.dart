// lib/data/drift/daos/subtask_dao.dart
// Subtask DAO

import 'package:drift/drift.dart';

import '../database.dart';
import '../tables/subtasks.dart';
import '../tables/tasks.dart';

part 'subtask_dao.g.dart';

@DriftAccessor(tables: [Subtasks, Tasks])
class SubtaskDao extends DatabaseAccessor<AppDatabase> with _$SubtaskDaoMixin {
  SubtaskDao(super.db);

  Future<List<Subtask>> getSubtasksForTask(String ownerId, String taskId) {
    return (select(subtasks)
          ..where((s) => s.ownerId.equals(ownerId) & s.taskId.equals(taskId))
          ..orderBy([(s) => OrderingTerm(expression: s.sortOrder)]))
        .get();
  }

  Future<int> insertSubtask(SubtasksCompanion subtask) async {
    await _requireOwnedTask(subtask.ownerId.value, subtask.taskId.value);
    return into(subtasks).insert(subtask);
  }

  Future<bool> updateSubtask(SubtasksCompanion subtask) async {
    final ownerId = subtask.ownerId.value;
    await _requireOwnedTask(ownerId, subtask.taskId.value);
    final changed =
        await (update(subtasks)..where(
              (row) =>
                  row.id.equals(subtask.id.value) & row.ownerId.equals(ownerId),
            ))
            .write(subtask);
    return changed > 0;
  }

  Future<int> deleteSubtask(String ownerId, String id) => (delete(
    subtasks,
  )..where((s) => s.ownerId.equals(ownerId) & s.id.equals(id))).go();

  Future<void> _requireOwnedTask(String ownerId, String taskId) async {
    final parent =
        await (select(tasks)..where(
              (task) => task.ownerId.equals(ownerId) & task.id.equals(taskId),
            ))
            .getSingleOrNull();
    if (parent == null) {
      throw StateError('Subtask parent must belong to the subtask owner.');
    }
  }
}

typedef Subtask = SubtasksData;
