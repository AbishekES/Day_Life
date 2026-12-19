// lib/data/mappers/history_mapper.dart
// History mapper

import 'package:drift/drift.dart';
import 'package:day_life/data/drift/database.dart';
import 'package:day_life/domain/entities/history.dart';
import 'package:day_life/app/theme/app_enums.dart';

class HistoryMapper {
  static TaskHistoryEntity toEntity(TaskHistoryData h) => TaskHistoryEntity(
    id: h.id,
    ownerId: h.ownerId,
    taskId: h.taskId,
    fromStatus: h.fromStatus != null
        ? TaskStatus.values[h.fromStatus!.clamp(
            0,
            TaskStatus.values.length - 1,
          )]
        : null,
    toStatus:
        TaskStatus.values[h.toStatus.clamp(0, TaskStatus.values.length - 1)],
    changedAt: h.changedAt,
    metadata: h.metadata,
  );

  static TaskHistoryCompanion toCompanion(TaskHistoryEntity entity) =>
      TaskHistoryCompanion(
        id: Value(entity.id),
        ownerId: Value(entity.ownerId),
        taskId: Value(entity.taskId),
        fromStatus: Value(entity.fromStatus?.index),
        toStatus: Value(entity.toStatus.index),
        changedAt: Value(entity.changedAt),
        metadata: Value(entity.metadata),
      );

  static AlarmHistoryEntity toAlarmEntity(AlarmHistoryData h) =>
      AlarmHistoryEntity(
        id: h.id,
        ownerId: h.ownerId,
        alarmId: h.alarmId,
        event: AlarmHistoryEvent.fromInt(h.event),
        occurredAt: h.occurredAt,
        metadata: h.metadata,
      );

  static AlarmHistoryCompanion toAlarmCompanion(AlarmHistoryEntity entity) =>
      AlarmHistoryCompanion(
        id: Value(entity.id),
        ownerId: Value(entity.ownerId),
        alarmId: Value(entity.alarmId),
        event: Value(entity.event.value),
        occurredAt: Value(entity.occurredAt),
        metadata: Value(entity.metadata),
      );

  static ReminderHistoryEntity toReminderEntity(ReminderHistoryData h) =>
      ReminderHistoryEntity(
        id: h.id,
        ownerId: h.ownerId,
        reminderId: h.reminderId,
        event: ReminderHistoryEvent.fromInt(h.event),
        occurredAt: h.occurredAt,
        metadata: h.metadata,
      );

  static ReminderHistoryCompanion toReminderCompanion(
    ReminderHistoryEntity entity,
  ) => ReminderHistoryCompanion(
    id: Value(entity.id),
    ownerId: Value(entity.ownerId),
    reminderId: Value(entity.reminderId),
    event: Value(entity.event.value),
    occurredAt: Value(entity.occurredAt),
    metadata: Value(entity.metadata),
  );
}
