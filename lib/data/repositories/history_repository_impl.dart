// lib/data/repositories/history_repository_impl.dart
// History repository implementation

import 'package:day_life/data/drift/daos/history_dao.dart';
import 'package:day_life/data/mappers/history_mapper.dart';
import 'package:day_life/domain/entities/history.dart';
import 'package:day_life/domain/repositories/history_repository.dart';

class HistoryRepositoryImpl implements HistoryRepository {
  final HistoryDao _dao;

  HistoryRepositoryImpl(this._dao);

  @override
  Future<void> addTaskHistoryEntry(TaskHistoryEntity entry) {
    return _dao.addTaskHistoryEntry(HistoryMapper.toCompanion(entry));
  }

  @override
  Future<List<TaskHistoryEntity>> getTaskHistory(String ownerId, String taskId, {int limit = 100}) {
    return _dao.getTaskHistory(ownerId, taskId, limit: limit)
        .then((list) => list.map(HistoryMapper.toEntity).toList());
  }

  @override
  Future<List<TaskHistoryEntity>> getTaskHistoryForDateRange(String ownerId, int startDate, int endDate, {int limit = 500}) {
    return _dao.getTaskHistoryForDateRange(ownerId, startDate, endDate, limit: limit)
        .then((list) => list.map(HistoryMapper.toEntity).toList());
  }

  @override
  Future<void> addAlarmHistoryEntry(AlarmHistoryEntity entry) {
    return _dao.addAlarmHistoryEntry(HistoryMapper.toAlarmCompanion(entry));
  }

  @override
  Future<List<AlarmHistoryEntity>> getAlarmHistory(String ownerId, String alarmId, {int limit = 100}) {
    return _dao.getAlarmHistory(ownerId, alarmId, limit: limit)
        .then((list) => list.map(HistoryMapper.toAlarmEntity).toList());
  }

  @override
  Future<List<AlarmHistoryEntity>> getAlarmHistoryForDateRange(String ownerId, int startDate, int endDate, {int limit = 500}) {
    return _dao.getAlarmHistoryForDateRange(ownerId, startDate, endDate, limit: limit)
        .then((list) => list.map(HistoryMapper.toAlarmEntity).toList());
  }

  @override
  Future<void> addReminderHistoryEntry(ReminderHistoryEntity entry) {
    return _dao.addReminderHistoryEntry(HistoryMapper.toReminderCompanion(entry));
  }

  @override
  Future<List<ReminderHistoryEntity>> getReminderHistory(String ownerId, String reminderId, {int limit = 100}) {
    return _dao.getReminderHistory(ownerId, reminderId, limit: limit)
        .then((list) => list.map(HistoryMapper.toReminderEntity).toList());
  }

  @override
  Future<List<ReminderHistoryEntity>> getReminderHistoryForDateRange(String ownerId, int startDate, int endDate, {int limit = 500}) {
    return _dao.getReminderHistoryForDateRange(ownerId, startDate, endDate, limit: limit)
        .then((list) => list.map(HistoryMapper.toReminderEntity).toList());
  }
}