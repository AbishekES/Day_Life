// lib/data/drift/daos/history_dao.dart
// History DAO

import 'package:drift/drift.dart';

import '../database.dart';
import '../tables/task_history.dart';
import '../tables/alarm_history.dart';
import '../tables/reminder_history.dart';

part 'history_dao.g.dart';

@DriftAccessor(tables: [TaskHistory, AlarmHistory, ReminderHistory])
class HistoryDao extends DatabaseAccessor<AppDatabase> with _$HistoryDaoMixin {
  HistoryDao(super.db);

  // Task History
  Future<void> addTaskHistoryEntry(TaskHistoryCompanion entry) async {
    final ownerId = entry.ownerId.value;
    final taskId = entry.taskId.value;
    final parent =
        await (select(attachedDatabase.tasks)..where(
              (task) => task.ownerId.equals(ownerId) & task.id.equals(taskId),
            ))
            .getSingleOrNull();
    if (parent == null) {
      throw StateError('History task must belong to the history owner.');
    }
    await into(taskHistory).insert(entry);
  }

  Future<List<TaskHistoryData>> getTaskHistory(
    String ownerId,
    String taskId, {
    int limit = 100,
  }) {
    return (select(attachedDatabase.taskHistory)
          ..where((h) => h.ownerId.equals(ownerId) & h.taskId.equals(taskId))
          ..orderBy([
            (h) =>
                OrderingTerm(expression: h.changedAt, mode: OrderingMode.desc),
          ])
          ..limit(limit))
        .get();
  }

  Future<List<TaskHistoryData>> getTaskHistoryForDateRange(
    String ownerId,
    int startDate,
    int endDate, {
    int limit = 500,
  }) {
    return (select(attachedDatabase.taskHistory)
          ..where(
            (h) =>
                h.ownerId.equals(ownerId) &
                h.changedAt.isBetweenValues(startDate, endDate),
          )
          ..orderBy([
            (h) =>
                OrderingTerm(expression: h.changedAt, mode: OrderingMode.desc),
          ])
          ..limit(limit))
        .get();
  }

  // Alarm History
  Future<void> addAlarmHistoryEntry(AlarmHistoryCompanion entry) async {
    final ownerId = entry.ownerId.value;
    final alarmId = entry.alarmId.value;
    final parent =
        await (select(attachedDatabase.alarms)..where(
              (alarm) =>
                  alarm.ownerId.equals(ownerId) & alarm.id.equals(alarmId),
            ))
            .getSingleOrNull();
    if (parent == null) {
      throw StateError(
        'Alarm history parent must belong to the history owner.',
      );
    }
    await into(attachedDatabase.alarmHistory).insert(entry);
  }

  Future<List<AlarmHistoryData>> getAlarmHistory(
    String ownerId,
    String alarmId, {
    int limit = 100,
  }) {
    return (select(attachedDatabase.alarmHistory)
          ..where((h) => h.ownerId.equals(ownerId) & h.alarmId.equals(alarmId))
          ..orderBy([
            (h) =>
                OrderingTerm(expression: h.occurredAt, mode: OrderingMode.desc),
          ])
          ..limit(limit))
        .get();
  }

  Future<List<AlarmHistoryData>> getAlarmHistoryForDateRange(
    String ownerId,
    int startDate,
    int endDate, {
    int limit = 500,
  }) {
    return (select(attachedDatabase.alarmHistory)
          ..where(
            (h) =>
                h.ownerId.equals(ownerId) &
                h.occurredAt.isBetweenValues(startDate, endDate),
          )
          ..orderBy([
            (h) =>
                OrderingTerm(expression: h.occurredAt, mode: OrderingMode.desc),
          ])
          ..limit(limit))
        .get();
  }

  // Reminder History
  Future<void> addReminderHistoryEntry(ReminderHistoryCompanion entry) async {
    final ownerId = entry.ownerId.value;
    final reminderId = entry.reminderId.value;
    final parent =
        await (select(attachedDatabase.reminders)..where(
              (reminder) =>
                  reminder.ownerId.equals(ownerId) &
                  reminder.id.equals(reminderId),
            ))
            .getSingleOrNull();
    if (parent == null) {
      throw StateError(
        'Reminder history parent must belong to the history owner.',
      );
    }
    await into(attachedDatabase.reminderHistory).insert(entry);
  }

  Future<List<ReminderHistoryData>> getReminderHistory(
    String ownerId,
    String reminderId, {
    int limit = 100,
  }) {
    return (select(attachedDatabase.reminderHistory)
          ..where(
            (h) => h.ownerId.equals(ownerId) & h.reminderId.equals(reminderId),
          )
          ..orderBy([
            (h) =>
                OrderingTerm(expression: h.occurredAt, mode: OrderingMode.desc),
          ])
          ..limit(limit))
        .get();
  }

  Future<List<ReminderHistoryData>> getReminderHistoryForDateRange(
    String ownerId,
    int startDate,
    int endDate, {
    int limit = 500,
  }) {
    return (select(attachedDatabase.reminderHistory)
          ..where(
            (h) =>
                h.ownerId.equals(ownerId) &
                h.occurredAt.isBetweenValues(startDate, endDate),
          )
          ..orderBy([
            (h) =>
                OrderingTerm(expression: h.occurredAt, mode: OrderingMode.desc),
          ])
          ..limit(limit))
        .get();
  }
}
