// lib/data/repositories/task_repository_impl.dart
// Task repository implementation

import 'package:day_life/data/drift/daos/task_dao.dart';
import 'package:day_life/data/drift/daos/reminder_dao.dart';
import 'package:day_life/data/drift/daos/alarm_dao.dart';
import 'package:day_life/data/mappers/task_mapper.dart';
import 'package:day_life/data/mappers/reminder_mapper.dart';
import 'package:day_life/data/mappers/alarm_mapper.dart';
import 'package:day_life/data/mappers/history_mapper.dart';
import 'package:day_life/data/drift/database.dart';
import 'package:drift/drift.dart';
import 'package:day_life/domain/entities/task.dart';
import 'package:day_life/domain/entities/subtask.dart';
import 'package:day_life/domain/entities/reminder.dart';
import 'package:day_life/domain/entities/alarm.dart';
import 'package:day_life/domain/entities/history.dart';
import 'package:day_life/domain/repositories/task_repository.dart';
import 'package:day_life/app/theme/app_enums.dart';

class TaskRepositoryImpl implements TaskRepository {
  final TaskDao _taskDao;
  final ReminderDao _reminderDao;
  final AlarmDao _alarmDao;

  TaskRepositoryImpl(this._taskDao, this._reminderDao, this._alarmDao);

  @override
  Stream<List<TaskEntity>> watchTasksForDate(
    String ownerId,
    int date, {
    bool includeArchived = false,
  }) {
    return _taskDao
        .watchTasksForDate(ownerId, date, includeArchived: includeArchived)
        .map((list) => list.map(_toEntity).toList());
  }

  @override
  Future<List<TaskEntity>> getTasksForDate(
    String ownerId,
    int date, {
    bool includeArchived = false,
  }) {
    return _taskDao
        .getTasksForDate(ownerId, date, includeArchived: includeArchived)
        .then((list) => list.map(_toEntity).toList());
  }

  @override
  Stream<List<TaskEntity>> watchTasksForDateRange(
    String ownerId,
    int startDate,
    int endDate, {
    bool includeArchived = false,
  }) {
    return _taskDao
        .watchTasksForDateRange(
          ownerId,
          startDate,
          endDate,
          includeArchived: includeArchived,
        )
        .map((list) => list.map(_toEntity).toList());
  }

  @override
  Future<List<TaskEntity>> getTasksByStatus(
    String ownerId,
    TaskStatus status, {
    bool includeArchived = false,
  }) {
    return _taskDao
        .getTasksByStatus(
          ownerId,
          status.index,
          includeArchived: includeArchived,
        )
        .then((list) => list.map(_toEntity).toList());
  }

  @override
  Future<TaskEntity?> getTaskById(String ownerId, String id) {
    return _taskDao
        .getTaskById(ownerId, id)
        .then((t) => t != null ? _toEntity(t) : null);
  }

  @override
  Future<List<TaskEntity>> searchTasks(
    String ownerId,
    String query, {
    TaskStatus? status,
    Priority? priority,
    String? categoryId,
    List<String>? tagIds,
    int? startDate,
    int? endDate,
    bool includeArchived = false,
    int limit = 50,
  }) {
    return _taskDao
        .searchTasks(
          ownerId,
          query,
          status: status?.index,
          priority: priority?.index,
          categoryId: categoryId,
          tagIds: tagIds,
          startDate: startDate,
          endDate: endDate,
          includeArchived: includeArchived,
          limit: limit,
        )
        .then((list) => list.map(_toEntity).toList());
  }

  @override
  Future<String> createTask(TaskEntity task) async {
    await _taskDao.insertTask(TaskMapper.toCompanion(task));
    return task.id;
  }

  @override
  Future<void> updateTask(TaskEntity task) async {
    await _taskDao.updateTask(TaskMapper.toCompanion(task));
  }

  @override
  Future<void> deleteTask(String ownerId, String taskId) async {
    await _taskDao.hardDeleteTask(ownerId, taskId);
  }

  @override
  Future<void> softDeleteTask(String ownerId, String taskId) async {
    await _taskDao.softDeleteTask(
      ownerId,
      taskId,
      DateTime.now().millisecondsSinceEpoch,
    );
  }

  @override
  Future<int> bulkUpdateStatus(
    String ownerId,
    List<String> taskIds,
    TaskStatus status, {
    String? metadata,
  }) {
    return _taskDao.bulkUpdateStatus(
      ownerId,
      taskIds,
      status.index,
      DateTime.now().millisecondsSinceEpoch,
      metadata: metadata,
    );
  }

  @override
  Future<int> bulkReschedule(
    String ownerId,
    List<String> taskIds,
    int newDate,
  ) {
    return _taskDao.bulkReschedule(
      ownerId,
      taskIds,
      newDate,
      DateTime.now().millisecondsSinceEpoch,
    );
  }

  @override
  Future<int> bulkComplete(String ownerId, List<String> taskIds) =>
      bulkUpdateStatus(ownerId, taskIds, TaskStatus.completed);

  @override
  Future<int> bulkSkip(String ownerId, List<String> taskIds) =>
      bulkUpdateStatus(ownerId, taskIds, TaskStatus.skipped);

  @override
  Future<int> bulkArchive(String ownerId, List<String> taskIds) {
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    return _taskDao
        .bulkUpdateStatus(
          ownerId,
          taskIds,
          TaskStatus.upcoming.index,
          timestamp,
          metadata: '{"reason": "bulk_archive"}',
        )
        .then((count) async {
          for (final id in taskIds) {
            await _taskDao.updateTask(
              TasksCompanion(
                id: Value(id),
                ownerId: Value(ownerId),
                isArchived: const Value(true),
                archivedAt: Value(timestamp),
                updatedAt: Value(timestamp),
              ),
            );
          }
          return count;
        });
  }

  @override
  Future<int> bulkDelete(String ownerId, List<String> taskIds) async {
    int count = 0;
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    for (final id in taskIds) {
      if (await _taskDao.softDeleteTask(ownerId, id, timestamp)) {
        count++;
      }
    }
    return count;
  }

  @override
  Future<List<SubtaskEntity>> getSubtasksForTask(
    String ownerId,
    String taskId,
  ) {
    return _taskDao
        .getSubtasksForTask(ownerId, taskId)
        .then(
          (list) => list
              .map(
                (s) => SubtaskEntity(
                  id: s.id,
                  ownerId: s.ownerId,
                  taskId: s.taskId,
                  title: s.title,
                  isCompleted: s.isCompleted,
                  sortOrder: s.sortOrder,
                  createdAt: s.createdAt,
                  updatedAt: s.updatedAt,
                  completedAt: s.completedAt,
                ),
              )
              .toList(),
        );
  }

  @override
  Future<String> createSubtask(SubtaskEntity subtask) async {
    await _taskDao.insertSubtask(
      SubtasksCompanion(
        id: Value(subtask.id),
        ownerId: Value(subtask.ownerId),
        taskId: Value(subtask.taskId),
        title: Value(subtask.title),
        isCompleted: Value(subtask.isCompleted),
        sortOrder: Value(subtask.sortOrder),
        createdAt: Value(subtask.createdAt),
        updatedAt: Value(subtask.updatedAt),
        completedAt: Value(subtask.completedAt),
      ),
    );
    return subtask.id;
  }

  @override
  Future<void> updateSubtask(SubtaskEntity subtask) async {
    await _taskDao.updateSubtask(
      SubtasksCompanion(
        id: Value(subtask.id),
        ownerId: Value(subtask.ownerId),
        taskId: Value(subtask.taskId),
        title: Value(subtask.title),
        isCompleted: Value(subtask.isCompleted),
        sortOrder: Value(subtask.sortOrder),
        updatedAt: Value(subtask.updatedAt),
        completedAt: Value(subtask.completedAt),
      ),
    );
  }

  @override
  Future<void> deleteSubtask(String ownerId, String subtaskId) {
    return _taskDao.deleteSubtask(ownerId, subtaskId);
  }

  @override
  Future<int> bulkUpdateSubtaskCompletion(
    String ownerId,
    String taskId,
    List<String> subtaskIds,
    bool completed,
  ) {
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    return _taskDao.bulkUpdateSubtaskCompletion(
      ownerId,
      taskId,
      subtaskIds,
      completed,
      timestamp,
    );
  }

  @override
  Future<void> setTaskTags(String ownerId, String taskId, List<String> tagIds) {
    return _taskDao.setTaskTags(ownerId, taskId, tagIds);
  }

  @override
  Future<List<String>> getTaskTagIds(String ownerId, String taskId) {
    return _taskDao.getTaskTagIds(ownerId, taskId);
  }

  @override
  Future<List<ReminderEntity>> getRemindersForTask(
    String ownerId,
    String taskId,
  ) {
    return _reminderDao
        .getRemindersForTask(ownerId, taskId)
        .then((list) => list.map(ReminderMapper.toEntity).toList());
  }

  @override
  Future<List<AlarmEntity>> getAlarmsForTask(String ownerId, String taskId) {
    return _alarmDao
        .getAlarmsForTask(ownerId, taskId)
        .then((list) => list.map(AlarmMapper.toEntity).toList());
  }

  @override
  Future<void> cancelTriggersForTask(String ownerId, String taskId) {
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    return _taskDao.cancelTriggersForTask(ownerId, taskId, timestamp);
  }

  @override
  Future<List<TaskHistoryEntity>> getTaskHistory(
    String ownerId,
    String taskId,
  ) {
    return _taskDao
        .getTaskHistory(ownerId, taskId)
        .then((list) => list.map(HistoryMapper.toEntity).toList());
  }

  @override
  Future<List<TaskEntity>> findOverlappingTasks(
    String ownerId,
    int date,
    int startTime,
    int endTime, {
    String? excludeTaskId,
  }) {
    return _taskDao
        .findOverlappingTasks(
          ownerId,
          date,
          startTime,
          endTime,
          excludeTaskId: excludeTaskId,
        )
        .then((list) => list.map(_toEntity).toList());
  }

  TaskEntity _toEntity(TaskWithDetails details) => TaskMapper.toEntity(
    details.task,
    subtasks: details.subtasks,
    tags: details.tags,
    reminders: details.reminders,
    alarms: details.alarms,
    category: details.category,
  );
}
