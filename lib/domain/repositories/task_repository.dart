// lib/domain/repositories/task_repository.dart
// Task repository interface

import 'package:day_life/domain/entities/task.dart';
import 'package:day_life/domain/entities/subtask.dart';
import 'package:day_life/domain/entities/reminder.dart';
import 'package:day_life/domain/entities/alarm.dart';
import 'package:day_life/domain/entities/history.dart';
import 'package:day_life/app/theme/app_enums.dart';

abstract class TaskRepository {
  // Queries
  Stream<List<TaskEntity>> watchTasksForDate(String ownerId, int date, {bool includeArchived = false});
  Future<List<TaskEntity>> getTasksForDate(String ownerId, int date, {bool includeArchived = false});
  Stream<List<TaskEntity>> watchTasksForDateRange(String ownerId, int startDate, int endDate, {bool includeArchived = false});
  Future<List<TaskEntity>> getTasksByStatus(String ownerId, TaskStatus status, {bool includeArchived = false});
  Future<TaskEntity?> getTaskById(String ownerId, String id);
  Future<List<TaskEntity>> searchTasks(String ownerId, String query, {
    TaskStatus? status,
    Priority? priority,
    String? categoryId,
    List<String>? tagIds,
    int? startDate,
    int? endDate,
    bool includeArchived = false,
    int limit = 50,
  });

  // Mutations
  Future<String> createTask(TaskEntity task);
  Future<void> updateTask(TaskEntity task);
  Future<void> deleteTask(String ownerId, String taskId);
  Future<void> softDeleteTask(String ownerId, String taskId);
  Future<int> bulkUpdateStatus(String ownerId, List<String> taskIds, TaskStatus status, {String? metadata});
  Future<int> bulkReschedule(String ownerId, List<String> taskIds, int newDate);
  Future<int> bulkComplete(String ownerId, List<String> taskIds);
  Future<int> bulkSkip(String ownerId, List<String> taskIds);
  Future<int> bulkArchive(String ownerId, List<String> taskIds);
  Future<int> bulkDelete(String ownerId, List<String> taskIds);

  // Subtasks
  Future<List<SubtaskEntity>> getSubtasksForTask(String ownerId, String taskId);
  Future<String> createSubtask(SubtaskEntity subtask);
  Future<void> updateSubtask(SubtaskEntity subtask);
  Future<void> deleteSubtask(String ownerId, String subtaskId);
  Future<int> bulkUpdateSubtaskCompletion(String ownerId, String taskId, List<String> subtaskIds, bool completed);

  // Tags
  Future<void> setTaskTags(String ownerId, String taskId, List<String> tagIds);
  Future<List<String>> getTaskTagIds(String ownerId, String taskId);

  // Reminders & Alarms (delegated)
  Future<List<ReminderEntity>> getRemindersForTask(String ownerId, String taskId);
  Future<List<AlarmEntity>> getAlarmsForTask(String ownerId, String taskId);
  Future<void> cancelTriggersForTask(String ownerId, String taskId);

  // History
  Future<List<TaskHistoryEntity>> getTaskHistory(String ownerId, String taskId);

  // Overlap detection
  Future<List<TaskEntity>> findOverlappingTasks(String ownerId, int date, int startTime, int endTime, {String? excludeTaskId});
}