// lib/data/drift/daos/task_dao.dart
// Task DAO - central data access for tasks

import 'package:drift/drift.dart';

import '../database.dart';
import '../tables/tasks.dart';
import '../tables/subtasks.dart';
import '../tables/task_tags.dart';
import '../tables/reminders.dart';
import '../tables/alarms.dart';
import '../tables/task_history.dart';
import '../tables/categories.dart';
import '../tables/tags.dart';

part 'task_dao.g.dart';

@DriftAccessor(
  tables: [
    Tasks,
    Subtasks,
    TaskTags,
    Reminders,
    Alarms,
    TaskHistory,
    Categories,
    Tags,
  ],
)
class TaskDao extends DatabaseAccessor<AppDatabase> with _$TaskDaoMixin {
  TaskDao(super.db);

  // ============================================================
  // BASIC QUERIES
  // ============================================================

  Stream<List<TaskWithDetails>> watchTasksForDate(
    String ownerId,
    int date, {
    bool includeArchived = false,
  }) {
    final query = select(tasks)
      ..where(
        (t) =>
            t.ownerId.equals(ownerId) &
            t.date.equals(date) &
            t.isDeleted.equals(false) &
            (includeArchived ? Constant(true) : t.isArchived.equals(false)),
      )
      ..orderBy([
        (t) => OrderingTerm(expression: t.isAllDay, mode: OrderingMode.desc),
        (t) => OrderingTerm(
          expression: t.startTime,
          mode: OrderingMode.asc,
          nulls: NullsOrder.last,
        ),
      ]);
    return query.watch().asyncMap((rows) => Future.wait(rows.map(_enrichTask)));
  }

  Future<List<TaskWithDetails>> getTasksForDate(
    String ownerId,
    int date, {
    bool includeArchived = false,
  }) {
    final query = select(tasks)
      ..where(
        (t) =>
            t.ownerId.equals(ownerId) &
            t.date.equals(date) &
            t.isDeleted.equals(false) &
            (includeArchived ? Constant(true) : t.isArchived.equals(false)),
      )
      ..orderBy([
        (t) => OrderingTerm(expression: t.isAllDay, mode: OrderingMode.desc),
        (t) => OrderingTerm(
          expression: t.startTime,
          mode: OrderingMode.asc,
          nulls: NullsOrder.last,
        ),
      ]);
    return query.get().then((rows) => Future.wait(rows.map(_enrichTask)));
  }

  Stream<List<TaskWithDetails>> watchTasksForDateRange(
    String ownerId,
    int startDate,
    int endDate, {
    bool includeArchived = false,
  }) {
    final query = select(tasks)
      ..where(
        (t) =>
            t.ownerId.equals(ownerId) &
            t.date.isBetweenValues(startDate, endDate) &
            t.isDeleted.equals(false) &
            (includeArchived ? Constant(true) : t.isArchived.equals(false)),
      )
      ..orderBy([
        (t) => OrderingTerm(expression: t.date),
        (t) => OrderingTerm(expression: t.isAllDay, mode: OrderingMode.desc),
        (t) => OrderingTerm(
          expression: t.startTime,
          mode: OrderingMode.asc,
          nulls: NullsOrder.last,
        ),
      ]);
    return query.watch().asyncMap((rows) => Future.wait(rows.map(_enrichTask)));
  }

  Future<List<TaskWithDetails>> getTasksByStatus(
    String ownerId,
    int status, {
    bool includeArchived = false,
  }) {
    final query = select(tasks)
      ..where(
        (t) =>
            t.ownerId.equals(ownerId) &
            t.status.equals(status) &
            t.isDeleted.equals(false) &
            (includeArchived ? Constant(true) : t.isArchived.equals(false)),
      )
      ..orderBy([
        (t) => OrderingTerm(expression: t.date),
        (t) => OrderingTerm(
          expression: t.startTime,
          mode: OrderingMode.asc,
          nulls: NullsOrder.last,
        ),
      ]);
    return query.get().then((rows) => Future.wait(rows.map(_enrichTask)));
  }

  Future<TaskWithDetails?> getTaskById(String ownerId, String id) {
    return (select(tasks)
          ..where((t) => t.ownerId.equals(ownerId) & t.id.equals(id)))
        .getSingleOrNull()
        .then((task) => task != null ? _enrichTask(task) : null);
  }

  Future<List<TaskWithDetails>> searchTasks(
    String ownerId,
    String query, {
    int? status,
    int? priority,
    String? categoryId,
    List<String>? tagIds,
    int? startDate,
    int? endDate,
    bool includeArchived = false,
    int limit = 50,
  }) {
    var q = select(tasks)
      ..where(
        (t) =>
            t.ownerId.equals(ownerId) &
            t.isDeleted.equals(false) &
            (includeArchived ? Constant(true) : t.isArchived.equals(false)) &
            (t.title.like('%$query%') |
                t.description.like('%$query%') |
                t.notes.like('%$query%')),
      );

    if (status != null) {
      q = q..where((t) => t.status.equals(status));
    }
    if (priority != null) {
      q = q..where((t) => t.priority.equals(priority));
    }
    if (categoryId != null) {
      q = q..where((t) => t.categoryId.equals(categoryId));
    }
    if (startDate != null) {
      q = q..where((t) => t.date.isBiggerOrEqualValue(startDate));
    }
    if (endDate != null) {
      q = q..where((t) => t.date.isSmallerOrEqualValue(endDate));
    }
    if (tagIds != null && tagIds.isNotEmpty) {
      final matchingTaskIds = selectOnly(taskTags)
        ..addColumns([taskTags.taskId])
        ..where(taskTags.ownerId.equals(ownerId) & taskTags.tagId.isIn(tagIds));
      q = q..where((t) => t.id.isInQuery(matchingTaskIds));
    }

    q = q
      ..limit(limit)
      ..orderBy([
        (t) => OrderingTerm(expression: t.date),
        (t) => OrderingTerm(
          expression: t.startTime,
          mode: OrderingMode.asc,
          nulls: NullsOrder.last,
        ),
      ]);

    return q.get().then((rows) => Future.wait(rows.map(_enrichTask)));
  }

  // ============================================================
  // MUTATIONS
  // ============================================================

  Future<int> insertTask(TasksCompanion task) async {
    final ownerId = task.ownerId.value;
    final categoryId = task.categoryId.value;
    if (categoryId != null &&
        await (select(categories)..where(
                  (category) =>
                      category.ownerId.equals(ownerId) &
                      category.id.equals(categoryId),
                ))
                .getSingleOrNull() ==
            null) {
      throw StateError('Task category must belong to the task owner.');
    }

    final seriesId = task.recurrenceSeriesId.value;
    if (seriesId != null &&
        await (select(recurrenceSeries)..where(
                  (series) =>
                      series.ownerId.equals(ownerId) &
                      series.id.equals(seriesId),
                ))
                .getSingleOrNull() ==
            null) {
      throw StateError('Task recurrence series must belong to the task owner.');
    }

    return into(tasks).insert(task);
  }

  Future<bool> updateTask(TasksCompanion task) async {
    final id = task.id.value;
    final ownerId = task.ownerId.value;
    final existing =
        await (select(tasks)
              ..where((row) => row.id.equals(id) & row.ownerId.equals(ownerId)))
            .getSingleOrNull();
    if (existing == null) return false;

    await _validateTaskReferences(
      ownerId,
      task.categoryId.present ? task.categoryId.value : existing.categoryId,
      task.recurrenceSeriesId.present
          ? task.recurrenceSeriesId.value
          : existing.recurrenceSeriesId,
    );
    final changed =
        await (update(tasks)
              ..where((row) => row.id.equals(id) & row.ownerId.equals(ownerId)))
            .write(task);
    return changed > 0;
  }

  Future<bool> softDeleteTask(String ownerId, String taskId, int timestamp) {
    return transaction(() async {
      final changed =
          await (update(tasks)
                ..where((t) => t.ownerId.equals(ownerId) & t.id.equals(taskId)))
              .write(
                TasksCompanion(
                  isDeleted: const Value(true),
                  updatedAt: Value(timestamp),
                ),
              );
      if (changed == 0) return false;
      await (delete(reminders)
            ..where((r) => r.ownerId.equals(ownerId) & r.taskId.equals(taskId)))
          .go();
      await (delete(alarms)
            ..where((a) => a.ownerId.equals(ownerId) & a.taskId.equals(taskId)))
          .go();
      await into(taskHistory).insert(
        TaskHistoryCompanion(
          ownerId: Value(ownerId),
          taskId: Value(taskId),
          toStatus: const Value(4),
          changedAt: Value(timestamp),
          metadata: Value('{"reason": "deleted"}'),
        ),
      );
      return true;
    });
  }

  Future<int> hardDeleteTask(String ownerId, String taskId) {
    return (delete(
      tasks,
    )..where((t) => t.ownerId.equals(ownerId) & t.id.equals(taskId))).go();
  }

  Future<List<SubtasksData>> getSubtasksForTask(String ownerId, String taskId) {
    return (select(subtasks)
          ..where(
            (subtask) =>
                subtask.ownerId.equals(ownerId) & subtask.taskId.equals(taskId),
          )
          ..orderBy([(subtask) => OrderingTerm(expression: subtask.sortOrder)]))
        .get();
  }

  Future<int> insertSubtask(SubtasksCompanion subtask) async {
    final ownerId = subtask.ownerId.value;
    final taskId = subtask.taskId.value;
    await _requireOwnedTask(ownerId, taskId);
    return into(subtasks).insert(subtask);
  }

  Future<bool> updateSubtask(SubtasksCompanion subtask) async {
    final id = subtask.id.value;
    final ownerId = subtask.ownerId.value;
    await _requireOwnedTask(ownerId, subtask.taskId.value);
    final changed =
        await (update(subtasks)
              ..where((row) => row.id.equals(id) & row.ownerId.equals(ownerId)))
            .write(subtask);
    return changed > 0;
  }

  Future<int> deleteSubtask(String ownerId, String subtaskId) {
    return (delete(subtasks)..where(
          (row) => row.ownerId.equals(ownerId) & row.id.equals(subtaskId),
        ))
        .go();
  }

  Future<int> bulkUpdateSubtaskCompletion(
    String ownerId,
    String taskId,
    List<String> subtaskIds,
    bool completed,
    int timestamp,
  ) {
    if (subtaskIds.isEmpty) return Future.value(0);
    return transaction(() async {
      return (update(subtasks)..where(
            (row) =>
                row.ownerId.equals(ownerId) &
                row.taskId.equals(taskId) &
                row.id.isIn(subtaskIds),
          ))
          .write(
            SubtasksCompanion(
              isCompleted: Value(completed),
              completedAt: Value(completed ? timestamp : null),
              updatedAt: Value(timestamp),
            ),
          );
    });
  }

  Future<void> setTaskTags(String ownerId, String taskId, List<String> tagIds) {
    return transaction(() async {
      final task =
          await (select(tasks)..where(
                (row) => row.ownerId.equals(ownerId) & row.id.equals(taskId),
              ))
              .getSingleOrNull();
      if (task == null) {
        throw StateError('Task must belong to the requested owner.');
      }

      final uniqueTagIds = tagIds.toSet();
      for (final tagId in uniqueTagIds) {
        final tag =
            await (select(tags)..where(
                  (row) => row.ownerId.equals(ownerId) & row.id.equals(tagId),
                ))
                .getSingleOrNull();
        if (tag == null) {
          throw StateError('Task tags must belong to the task owner.');
        }
      }

      await (delete(taskTags)..where(
            (row) => row.ownerId.equals(ownerId) & row.taskId.equals(taskId),
          ))
          .go();
      for (final tagId in uniqueTagIds) {
        await into(taskTags).insert(
          TaskTagsCompanion(
            ownerId: Value(ownerId),
            taskId: Value(taskId),
            tagId: Value(tagId),
          ),
        );
      }
    });
  }

  Future<List<String>> getTaskTagIds(String ownerId, String taskId) {
    return (select(taskTags)..where(
          (row) => row.ownerId.equals(ownerId) & row.taskId.equals(taskId),
        ))
        .get()
        .then((rows) => rows.map((row) => row.tagId).toList());
  }

  Future<void> cancelTriggersForTask(
    String ownerId,
    String taskId,
    int timestamp,
  ) {
    return transaction(() async {
      await (update(reminders)..where(
            (row) => row.ownerId.equals(ownerId) & row.taskId.equals(taskId),
          ))
          .write(
            RemindersCompanion(
              status: const Value(4),
              updatedAt: Value(timestamp),
            ),
          );
      await (update(alarms)..where(
            (row) => row.ownerId.equals(ownerId) & row.taskId.equals(taskId),
          ))
          .write(
            AlarmsCompanion(
              status: const Value(4),
              updatedAt: Value(timestamp),
            ),
          );
    });
  }

  Future<List<TaskHistoryData>> getTaskHistory(String ownerId, String taskId) {
    return (select(taskHistory)
          ..where(
            (row) => row.ownerId.equals(ownerId) & row.taskId.equals(taskId),
          )
          ..orderBy([
            (row) => OrderingTerm(
              expression: row.changedAt,
              mode: OrderingMode.desc,
            ),
          ]))
        .get();
  }

  Future<List<TaskWithDetails>> findOverlappingTasks(
    String ownerId,
    int date,
    int startTime,
    int endTime, {
    String? excludeTaskId,
  }) async {
    final query = select(tasks)
      ..where(
        (task) =>
            task.ownerId.equals(ownerId) &
            task.date.equals(date) &
            task.isDeleted.equals(false) &
            task.startTime.isSmallerThanValue(endTime) &
            task.endTime.isBiggerThanValue(startTime) &
            task.startTime.isNotNull() &
            task.endTime.isNotNull(),
      );
    if (excludeTaskId != null) {
      query.where((task) => task.id.isNotValue(excludeTaskId));
    }
    return Future.wait((await query.get()).map(_enrichTask));
  }

  Future<TaskWithDetails> _enrichTask(TasksData task) async {
    final subtaskRows = await getSubtasksForTask(task.ownerId, task.id);
    final taskTagRows =
        await (select(taskTags)..where(
              (row) =>
                  row.ownerId.equals(task.ownerId) & row.taskId.equals(task.id),
            ))
            .get();
    final tagIds = taskTagRows.map((row) => row.tagId).toList();
    final tagRows = tagIds.isEmpty
        ? <TagsData>[]
        : await (select(tags)..where(
                (row) => row.ownerId.equals(task.ownerId) & row.id.isIn(tagIds),
              ))
              .get();
    final reminderRows =
        await (select(reminders)..where(
              (row) =>
                  row.ownerId.equals(task.ownerId) & row.taskId.equals(task.id),
            ))
            .get();
    final alarmRows =
        await (select(alarms)..where(
              (row) =>
                  row.ownerId.equals(task.ownerId) & row.taskId.equals(task.id),
            ))
            .get();
    final category = task.categoryId == null
        ? null
        : await (select(categories)..where(
                (row) =>
                    row.ownerId.equals(task.ownerId) &
                    row.id.equals(task.categoryId!),
              ))
              .getSingleOrNull();

    return (
      task: task,
      subtasks: subtaskRows,
      tags: tagRows,
      reminders: reminderRows,
      alarms: alarmRows,
      category: category,
    );
  }

  Future<int> bulkUpdateStatus(
    String ownerId,
    List<String> taskIds,
    int status,
    int timestamp, {
    String? metadata,
  }) {
    return transaction(() async {
      int count = 0;
      for (final id in taskIds) {
        final result =
            await (update(
              tasks,
            )..where((t) => t.ownerId.equals(ownerId) & t.id.equals(id))).write(
              TasksCompanion(
                status: Value(status),
                updatedAt: Value(timestamp),
                completedAt: status == 2
                    ? Value(timestamp)
                    : const Value.absent(),
                skippedAt: status == 4
                    ? Value(timestamp)
                    : const Value.absent(),
              ),
            );
        if (result > 0) {
          count++;
          await into(taskHistory).insert(
            TaskHistoryCompanion(
              ownerId: Value(ownerId),
              taskId: Value(id),
              toStatus: Value(status),
              changedAt: Value(timestamp),
              metadata: metadata != null
                  ? Value(metadata)
                  : const Value.absent(),
            ),
          );
        }
      }
      return count;
    });
  }

  Future<int> bulkReschedule(
    String ownerId,
    List<String> taskIds,
    int newDate,
    int timestamp,
  ) {
    return transaction(() async {
      var count = 0;
      for (final id in taskIds) {
        final changed =
            await (update(tasks)..where(
                  (task) =>
                      task.ownerId.equals(ownerId) &
                      task.id.equals(id) &
                      task.isDeleted.equals(false),
                ))
                .write(
                  TasksCompanion(
                    date: Value(newDate),
                    status: Value(0),
                    rescheduledAt: Value(timestamp),
                    updatedAt: Value(timestamp),
                  ),
                );
        if (changed > 0) count++;
      }
      return count;
    });
  }

  Future<void> _validateTaskReferences(
    String ownerId,
    String? categoryId,
    String? seriesId,
  ) async {
    if (categoryId != null &&
        await (select(categories)..where(
                  (category) =>
                      category.ownerId.equals(ownerId) &
                      category.id.equals(categoryId),
                ))
                .getSingleOrNull() ==
            null) {
      throw StateError('Task category must belong to the task owner.');
    }

    if (seriesId != null &&
        await (select(recurrenceSeries)..where(
                  (series) =>
                      series.ownerId.equals(ownerId) &
                      series.id.equals(seriesId),
                ))
                .getSingleOrNull() ==
            null) {
      throw StateError('Task recurrence series must belong to the task owner.');
    }
  }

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

typedef TaskWithDetails = ({
  TasksData task,
  List<SubtasksData> subtasks,
  List<TagsData> tags,
  List<RemindersData> reminders,
  List<AlarmsData> alarms,
  CategoriesData? category,
});
