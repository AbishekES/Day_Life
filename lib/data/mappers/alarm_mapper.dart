// lib/data/mappers/alarm_mapper.dart
// Alarm mapper

import 'package:drift/drift.dart';
import 'package:day_life/data/drift/database.dart';
import 'package:day_life/domain/entities/alarm.dart';

class AlarmMapper {
  static AlarmEntity toEntity(AlarmsData a) => AlarmEntity(
    id: a.id,
    ownerId: a.ownerId,
    taskId: a.taskId,
    triggerAt: a.triggerAt,
    repeatDaysMask: a.repeatDaysMask,
    isEnabled: a.isEnabled,
    osAlarmId: a.osAlarmId,
    alarmType: AlarmType.fromInt(a.alarmType),
    sound: a.sound,
    vibration: a.vibration,
    volume: a.volume,
    durationSeconds: a.durationSeconds,
    autoSilence: a.autoSilence,
    status: AlarmStatus.fromInt(a.status),
    snoozeCount: a.snoozeCount,
    maxSnoozeCount: a.maxSnoozeCount,
    createdAt: a.createdAt,
    updatedAt: a.updatedAt,
  );

  static AlarmsCompanion toCompanion(AlarmEntity entity) => AlarmsCompanion(
    id: Value(entity.id),
    ownerId: Value(entity.ownerId),
    taskId: Value(entity.taskId),
    triggerAt: Value(entity.triggerAt),
    repeatDaysMask: Value(entity.repeatDaysMask),
    isEnabled: Value(entity.isEnabled),
    osAlarmId: Value(entity.osAlarmId),
    alarmType: Value(entity.alarmType.value),
    sound: Value(entity.sound),
    vibration: Value(entity.vibration),
    volume: Value(entity.volume),
    durationSeconds: Value(entity.durationSeconds),
    autoSilence: Value(entity.autoSilence),
    status: Value(entity.status.value),
    snoozeCount: Value(entity.snoozeCount),
    maxSnoozeCount: Value(entity.maxSnoozeCount),
    createdAt: Value(entity.createdAt),
    updatedAt: Value(entity.updatedAt),
  );
}