// lib/domain/repositories/reminder_repository.dart
// Reminder repository interface

import 'package:day_life/domain/entities/reminder.dart';

abstract class ReminderRepository {
  Stream<List<ReminderEntity>> watchUpcomingReminders(String ownerId, {int limit = 50});
  Future<List<ReminderEntity>> getRemindersForTask(String ownerId, String taskId);
  Future<ReminderEntity?> getReminder(String ownerId, String id);
  Future<String> createReminder(ReminderEntity reminder);
  Future<void> updateReminder(ReminderEntity reminder);
  Future<void> updateReminderStatus(String ownerId, String id, ReminderStatus status);
  Future<void> incrementSnoozeCount(String ownerId, String id);
  Future<void> cancelReminder(String ownerId, String id);
  Future<void> deleteReminder(String ownerId, String id);
  Future<List<ReminderEntity>> getAllPendingReminders(String ownerId);
}