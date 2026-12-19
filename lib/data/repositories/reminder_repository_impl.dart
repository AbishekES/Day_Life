// lib/data/repositories/reminder_repository_impl.dart
// Reminder repository implementation

import 'package:day_life/data/drift/daos/reminder_dao.dart';
import 'package:day_life/data/mappers/reminder_mapper.dart';
import 'package:day_life/domain/entities/reminder.dart';
import 'package:day_life/domain/repositories/reminder_repository.dart';

class ReminderRepositoryImpl implements ReminderRepository {
  final ReminderDao _dao;

  ReminderRepositoryImpl(this._dao);

  @override
  Stream<List<ReminderEntity>> watchUpcomingReminders(String ownerId, {int limit = 50}) {
    return _dao.watchUpcomingReminders(ownerId, limit: limit)
        .map((list) => list.map((r) => ReminderMapper.toEntity(r.reminder)).toList());
  }

  @override
  Future<List<ReminderEntity>> getRemindersForTask(String ownerId, String taskId) {
    return _dao.getRemindersForTask(ownerId, taskId).then((list) => list.map(ReminderMapper.toEntity).toList());
  }

  @override
  Future<ReminderEntity?> getReminder(String ownerId, String id) {
    return _dao.getReminder(ownerId, id).then((r) => r != null ? ReminderMapper.toEntity(r) : null);
  }

  @override
  Future<String> createReminder(ReminderEntity reminder) async {
    await _dao.insertReminder(ReminderMapper.toCompanion(reminder));
    return reminder.id;
  }

  @override
  Future<void> updateReminder(ReminderEntity reminder) {
    return _dao.updateReminder(ReminderMapper.toCompanion(reminder));
  }

  @override
  Future<void> updateReminderStatus(String ownerId, String id, ReminderStatus status) {
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    return _dao.updateReminderStatus(ownerId, id, status.value, timestamp);
  }

  @override
  Future<void> incrementSnoozeCount(String ownerId, String id) {
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    return _dao.incrementSnoozeCount(ownerId, id, timestamp);
  }

  @override
  Future<void> cancelReminder(String ownerId, String id) {
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    return _dao.cancelReminder(ownerId, id, timestamp);
  }

  @override
  Future<void> deleteReminder(String ownerId, String id) {
    return _dao.deleteReminder(ownerId, id);
  }

  @override
  Future<List<ReminderEntity>> getAllPendingReminders(String ownerId) {
    return _dao.getAllPendingReminders(ownerId).then((list) => list.map(ReminderMapper.toEntity).toList());
  }
}