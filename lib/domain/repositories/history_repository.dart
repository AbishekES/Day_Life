// lib/domain/repositories/history_repository.dart
// History repository interface

import 'package:day_life/domain/entities/history.dart';

abstract class HistoryRepository {
  // Task History
  Future<void> addTaskHistoryEntry(TaskHistoryEntity entry);
  Future<List<TaskHistoryEntity>> getTaskHistory(String ownerId, String taskId, {int limit = 100});
  Future<List<TaskHistoryEntity>> getTaskHistoryForDateRange(String ownerId, int startDate, int endDate, {int limit = 500});

  // Alarm History
  Future<void> addAlarmHistoryEntry(AlarmHistoryEntity entry);
  Future<List<AlarmHistoryEntity>> getAlarmHistory(String ownerId, String alarmId, {int limit = 100});
  Future<List<AlarmHistoryEntity>> getAlarmHistoryForDateRange(String ownerId, int startDate, int endDate, {int limit = 500});

  // Reminder History
  Future<void> addReminderHistoryEntry(ReminderHistoryEntity entry);
  Future<List<ReminderHistoryEntity>> getReminderHistory(String ownerId, String reminderId, {int limit = 100});
  Future<List<ReminderHistoryEntity>> getReminderHistoryForDateRange(String ownerId, int startDate, int endDate, {int limit = 500});
}