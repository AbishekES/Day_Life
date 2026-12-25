import 'package:drift/drift.dart' show Value;

import '../database/app_database.dart';
import '../services/notification_service.dart';

/// Domain operations for reminders / alarms, on top of [AppDatabase] plus
/// notification scheduling.
class ReminderRepository {
  ReminderRepository(this.db, this.notifications);

  final AppDatabase db;
  final NotificationService notifications;

  Future<Reminder> get(int id) async =>
      (await (db.select(db.reminders)..where((t) => t.id.equals(id))).get())
          .first;

  Stream<List<Reminder>> watchAll() => db.watchReminders();

  Future<List<Reminder>> getAll() => db.getReminders();

  Future<List<Reminder>> getUpcoming() async {
    final now = DateTime.now().millisecondsSinceEpoch;
    return (await db.getReminders())
        .where((r) => !r.fired && r.fireAt >= now)
        .toList();
  }

  Future<List<Reminder>> getFired() async {
    final now = DateTime.now().millisecondsSinceEpoch;
    return (await db.getReminders())
        .where((r) => r.fired || r.fireAt < now)
        .toList();
  }

  Future<int> create({
    required String title,
    required DateTime fireAt,
    int? taskId,
    String channel = NotificationService.remindersChannel,
  }) async {
    final now = DateTime.now().millisecondsSinceEpoch;
    final id = await db.insertReminder(RemindersCompanion.insert(
      title: title,
      fireAt: fireAt.millisecondsSinceEpoch,
      taskId: Value(taskId),
      channel: Value(channel),
      fired: const Value(false),
      createdAt: now,
      updatedAt: Value(now),
    ));
    await notifications.schedule(
      id: id,
      title: title,
      body: 'DayLife reminder',
      at: fireAt,
      channel: channel,
    );
    return id;
  }

  Future<void> reschedule(int id, DateTime fireAt) async {
    final row = await get(id);
    await (db.update(db.reminders)..where((t) => t.id.equals(id))).write(
          RemindersCompanion(fireAt: Value(fireAt.millisecondsSinceEpoch)),
        );
    await notifications.cancel(id);
    await notifications.schedule(
      id: id,
      title: row.title,
      body: 'DayLife reminder',
      at: fireAt,
      channel: row.channel,
    );
  }

  /// Marks [id] as fired and cancels its scheduled notification.
  Future<void> markFired(int id) async {
    await (db.update(db.reminders)..where((t) => t.id.equals(id)))
        .write(const RemindersCompanion(fired: Value(true)));
    await notifications.cancel(id);
  }

  Future<void> remove(int id) async {
    await notifications.cancel(id);
    await db.deleteReminder(id);
  }

  /// Schedules notifications for every unfired, not-yet-due reminder.
  Future<void> rescheduleAll() async {
    for (final r in await db.getUnfiredReminders()) {
      final at = DateTime.fromMillisecondsSinceEpoch(r.fireAt);
      if (at.isBefore(DateTime.now())) {
        continue;
      }
      await notifications.schedule(
        id: r.id,
        title: r.title,
        body: 'DayLife reminder',
        at: at,
        channel: r.channel,
      );
    }
  }

  /// Cancels every scheduled notification (used on logout / delete-all).
  Future<void> cancelAll() => notifications.cancelAll();
}
