// lib/domain/repositories/alarm_repository.dart
// Alarm repository interface

import 'package:day_life/domain/entities/alarm.dart';

abstract class AlarmRepository {
  Stream<List<AlarmEntity>> watchUpcomingAlarms(String ownerId, {int limit = 50});
  Future<List<AlarmEntity>> getAlarmsForTask(String ownerId, String taskId);
  Future<List<AlarmEntity>> getStandaloneAlarms(String ownerId);
  Future<AlarmEntity?> getAlarm(String ownerId, String id);
  Future<String> createAlarm(AlarmEntity alarm);
  Future<void> updateAlarm(AlarmEntity alarm);
  Future<void> updateAlarmStatus(String ownerId, String id, AlarmStatus status);
  Future<void> incrementSnoozeCount(String ownerId, String id);
  Future<void> cancelAlarm(String ownerId, String id);
  Future<void> deleteAlarm(String ownerId, String id);
  Future<List<AlarmEntity>> getAllEnabledAlarms(String ownerId);
}