// lib/data/mappers/reminder_mapper.dart
// Reminder mapper

import 'package:drift/drift.dart';
import 'package:day_life/data/drift/database.dart';
import 'package:day_life/domain/entities/reminder.dart';

class ReminderMapper {
  static ReminderEntity toEntity(RemindersData r) => ReminderEntity(
    id: r.id,
    ownerId: r.ownerId,
    taskId: r.taskId,
    offsetMinutes: r.offsetMinutes,
    triggerAt: r.triggerAt,
    customTime: r.customTime,
    osNotificationId: r.osNotificationId,
    notificationChannel: r.notificationChannel,
    sound: r.sound,
    vibration: r.vibration,
    snoozeCount: r.snoozeCount,
    maxSnoozeCount: r.maxSnoozeCount,
    defaultSnoozeMinutes: r.defaultSnoozeMinutes,
    status: ReminderStatus.fromInt(r.status),
    createdAt: r.createdAt,
    updatedAt: r.updatedAt,
  );

  static RemindersCompanion toCompanion(ReminderEntity entity) => RemindersCompanion(
    id: Value(entity.id),
    ownerId: Value(entity.ownerId),
    taskId: Value(entity.taskId),
    offsetMinutes: Value(entity.offsetMinutes),
    triggerAt: Value(entity.triggerAt),
    customTime: Value(entity.customTime),
    osNotificationId: Value(entity.osNotificationId),
    notificationChannel: Value(entity.notificationChannel),
    sound: Value(entity.sound),
    vibration: Value(entity.vibration),
    snoozeCount: Value(entity.snoozeCount),
    maxSnoozeCount: Value(entity.maxSnoozeCount),
    defaultSnoozeMinutes: Value(entity.defaultSnoozeMinutes),
    status: Value(entity.status.value),
    createdAt: Value(entity.createdAt),
    updatedAt: Value(entity.updatedAt),
  );
}