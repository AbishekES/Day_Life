// lib/data/drift/daos/reminder_dao.dart
// Reminder DAO

import 'package:drift/drift.dart';

import '../database.dart';
import '../tables/reminders.dart';
import '../tables/tasks.dart';

part 'reminder_dao.g.dart';

@DriftAccessor(tables: [Reminders, Tasks])
class ReminderDao extends DatabaseAccessor<AppDatabase>
    with _$ReminderDaoMixin {
  ReminderDao(super.db);

  // Watch upcoming reminders for owner
  Stream<List<ReminderWithTask>> watchUpcomingReminders(
    String ownerId, {
    int limit = 50,
  }) {
    final now = DateTime.now().millisecondsSinceEpoch;
    final query = select(reminders)
      ..where(
        (r) =>
            r.ownerId.equals(ownerId) &
            r.status.equals(0) // scheduled
            &
            r.triggerAt.isBiggerOrEqualValue(now),
      )
      ..orderBy([(r) => OrderingTerm(expression: r.triggerAt)])
      ..limit(limit);
    return query.watch().asyncMap(
      (rows) => Future.wait(rows.map(_enrichReminder)),
    );
  }

  // Get reminders for a task
  Future<List<Reminder>> getRemindersForTask(String ownerId, String taskId) {
    return (select(
      reminders,
    )..where((r) => r.ownerId.equals(ownerId) & r.taskId.equals(taskId))).get();
  }

  // Get reminder by ID
  Future<Reminder?> getReminder(String ownerId, String id) {
    return (select(reminders)
          ..where((r) => r.ownerId.equals(ownerId) & r.id.equals(id)))
        .getSingleOrNull();
  }

  // Insert reminder
  Future<int> insertReminder(RemindersCompanion reminder) async {
    await _requireOwnedTask(reminder.ownerId.value, reminder.taskId.value);
    return into(reminders).insert(reminder);
  }

  // Update reminder
  Future<bool> updateReminder(RemindersCompanion reminder) async {
    final id = reminder.id.value;
    final ownerId = reminder.ownerId.value;
    final existing =
        await (select(reminders)
              ..where((row) => row.id.equals(id) & row.ownerId.equals(ownerId)))
            .getSingleOrNull();
    if (existing == null) return false;
    await _requireOwnedTask(
      ownerId,
      reminder.taskId.present ? reminder.taskId.value : existing.taskId,
    );
    final changed =
        await (update(reminders)
              ..where((row) => row.id.equals(id) & row.ownerId.equals(ownerId)))
            .write(reminder);
    return changed > 0;
  }

  // Update reminder status
  Future<int> updateReminderStatus(
    String ownerId,
    String id,
    int status,
    int timestamp,
  ) {
    return (update(
      reminders,
    )..where((r) => r.ownerId.equals(ownerId) & r.id.equals(id))).write(
      RemindersCompanion(status: Value(status), updatedAt: Value(timestamp)),
    );
  }

  // Increment snooze count
  Future<int> incrementSnoozeCount(String ownerId, String id, int timestamp) {
    return (update(
      reminders,
    )..where((r) => r.ownerId.equals(ownerId) & r.id.equals(id))).write(
      RemindersCompanion.custom(
        snoozeCount: const CustomExpression<int>('snooze_count + 1'),
        updatedAt: Variable<int>(timestamp),
      ),
    );
  }

  // Cancel reminder
  Future<int> cancelReminder(String ownerId, String id, int timestamp) {
    return (update(
      reminders,
    )..where((r) => r.ownerId.equals(ownerId) & r.id.equals(id))).write(
      RemindersCompanion(status: const Value(4), updatedAt: Value(timestamp)),
    );
  }

  // Delete reminder
  Future<int> deleteReminder(String ownerId, String id) {
    return (delete(
      reminders,
    )..where((r) => r.ownerId.equals(ownerId) & r.id.equals(id))).go();
  }

  // Get all pending reminders for rescheduling
  Future<List<Reminder>> getAllPendingReminders(String ownerId) {
    return (select(reminders)..where(
          (r) => r.ownerId.equals(ownerId) & r.status.isIn([0, 2]),
        )) // scheduled or snoozed
        .get();
  }

  Future<ReminderWithTask> _enrichReminder(Reminder reminder) async {
    final task =
        await (select(tasks)..where(
              (t) =>
                  t.ownerId.equals(reminder.ownerId) &
                  t.id.equals(reminder.taskId),
            ))
            .getSingleOrNull();
    return (reminder: reminder, task: task);
  }

  Future<void> _requireOwnedTask(String ownerId, String taskId) async {
    final parent =
        await (select(tasks)..where(
              (task) => task.ownerId.equals(ownerId) & task.id.equals(taskId),
            ))
            .getSingleOrNull();
    if (parent == null) {
      throw StateError('Reminder task must belong to the reminder owner.');
    }
  }
}

typedef Reminder = RemindersData;
typedef ReminderWithTask = ({Reminder reminder, Task? task});
typedef Task = TasksData;
