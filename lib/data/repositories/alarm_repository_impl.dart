// lib/data/repositories/alarm_repository_impl.dart
// Alarm repository implementation

import 'package:day_life/data/drift/daos/alarm_dao.dart';
import 'package:day_life/data/mappers/alarm_mapper.dart';
import 'package:day_life/domain/entities/alarm.dart';
import 'package:day_life/domain/repositories/alarm_repository.dart';

class AlarmRepositoryImpl implements AlarmRepository {
  final AlarmDao _dao;

  AlarmRepositoryImpl(this._dao);

  @override
  Stream<List<AlarmEntity>> watchUpcomingAlarms(String ownerId, {int limit = 50}) {
    return _dao.watchUpcomingAlarms(ownerId, limit: limit)
        .map((list) => list.map((a) => AlarmMapper.toEntity(a.alarm)).toList());
  }

  @override
  Future<List<AlarmEntity>> getAlarmsForTask(String ownerId, String taskId) {
    return _dao.getAlarmsForTask(ownerId, taskId).then((list) => list.map(AlarmMapper.toEntity).toList());
  }

  @override
  Future<List<AlarmEntity>> getStandaloneAlarms(String ownerId) {
    return _dao.getStandaloneAlarms(ownerId).then((list) => list.map(AlarmMapper.toEntity).toList());
  }

  @override
  Future<AlarmEntity?> getAlarm(String ownerId, String id) {
    return _dao.getAlarm(ownerId, id).then((a) => a != null ? AlarmMapper.toEntity(a) : null);
  }

  @override
  Future<String> createAlarm(AlarmEntity alarm) async {
    await _dao.insertAlarm(AlarmMapper.toCompanion(alarm));
    return alarm.id;
  }

  @override
  Future<void> updateAlarm(AlarmEntity alarm) {
    return _dao.updateAlarm(AlarmMapper.toCompanion(alarm));
  }

  @override
  Future<void> updateAlarmStatus(String ownerId, String id, AlarmStatus status) {
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    return _dao.updateAlarmStatus(ownerId, id, status.value, timestamp);
  }

  @override
  Future<void> incrementSnoozeCount(String ownerId, String id) {
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    return _dao.incrementSnoozeCount(ownerId, id, timestamp);
  }

  @override
  Future<void> cancelAlarm(String ownerId, String id) {
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    return _dao.cancelAlarm(ownerId, id, timestamp);
  }

  @override
  Future<void> deleteAlarm(String ownerId, String id) {
    return _dao.deleteAlarm(ownerId, id);
  }

  @override
  Future<List<AlarmEntity>> getAllEnabledAlarms(String ownerId) {
    return _dao.getAllEnabledAlarms(ownerId).then((list) => list.map(AlarmMapper.toEntity).toList());
  }
}