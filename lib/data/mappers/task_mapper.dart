// lib/data/mappers/task_mapper.dart
// Task mapper: Drift data class <-> Domain entity

import 'package:drift/drift.dart';
import 'package:day_life/data/drift/database.dart';
import 'package:day_life/domain/entities/task.dart';
import 'package:day_life/domain/entities/subtask.dart';
import 'package:day_life/domain/entities/tag.dart';
import 'package:day_life/domain/entities/category.dart';
import 'package:day_life/domain/entities/reminder.dart';
import 'package:day_life/domain/entities/alarm.dart';
import 'package:day_life/app/theme/app_enums.dart';

class TaskMapper {
  static TaskEntity toEntity(
    TasksData task, {
    List<SubtasksData> subtasks = const [],
    List<TagsData> tags = const [],
    List<RemindersData> reminders = const [],
    List<AlarmsData> alarms = const [],
    CategoriesData? category,
  }) {
    return TaskEntity(
      id: task.id,
      ownerId: task.ownerId,
      title: task.title,
      description: task.description,
      notes: task.notes,
      categoryId: task.categoryId,
      category: category != null ? _categoryToEntity(category) : null,
      priority: Priority.values[task.priority.clamp(0, Priority.values.length - 1)],
      status: TaskStatus.values[task.status.clamp(0, TaskStatus.values.length - 1)],
      date: task.date,
      startTime: task.startTime,
      endTime: task.endTime,
      isAllDay: task.isAllDay,
      isUntimed: task.isUntimed,
      recurrenceSeriesId: task.recurrenceSeriesId,
      recurrenceOverride: task.recurrenceOverride,
      originalDate: task.originalDate,
      subtasks: subtasks.map(_subtaskToEntity).toList(),
      tags: tags.map(_tagToEntity).toList(),
      reminders: reminders.map(_reminderToEntity).toList(),
      alarms: alarms.map(_alarmToEntity).toList(),
      createdAt: task.createdAt,
      updatedAt: task.updatedAt,
      completedAt: task.completedAt,
      skippedAt: task.skippedAt,
      rescheduledAt: task.rescheduledAt,
      archivedAt: task.archivedAt,
      isArchived: task.isArchived,
      isDeleted: task.isDeleted,
    );
  }

  static TasksCompanion toCompanion(TaskEntity entity) {
    return TasksCompanion(
      id: Value(entity.id),
      ownerId: Value(entity.ownerId),
      title: Value(entity.title),
      description: Value(entity.description),
      notes: Value(entity.notes),
      categoryId: Value(entity.categoryId),
      priority: Value(entity.priority.index),
      status: Value(entity.status.index),
      date: Value(entity.date),
      startTime: Value(entity.startTime),
      endTime: Value(entity.endTime),
      isAllDay: Value(entity.isAllDay),
      isUntimed: Value(entity.isUntimed),
      recurrenceSeriesId: Value(entity.recurrenceSeriesId),
      recurrenceOverride: Value(entity.recurrenceOverride),
      originalDate: Value(entity.originalDate),
      createdAt: Value(entity.createdAt),
      updatedAt: Value(entity.updatedAt),
      completedAt: Value(entity.completedAt),
      skippedAt: Value(entity.skippedAt),
      rescheduledAt: Value(entity.rescheduledAt),
      archivedAt: Value(entity.archivedAt),
      isArchived: Value(entity.isArchived),
      isDeleted: Value(entity.isDeleted),
    );
  }

  static ReminderEntity _reminderToEntity(RemindersData r) => ReminderEntity(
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

  static AlarmEntity _alarmToEntity(AlarmsData a) => AlarmEntity(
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

  static SubtaskEntity _subtaskToEntity(SubtasksData s) => SubtaskEntity(
    id: s.id,
    ownerId: s.ownerId,
    taskId: s.taskId,
    title: s.title,
    isCompleted: s.isCompleted,
    sortOrder: s.sortOrder,
    createdAt: s.createdAt,
    updatedAt: s.updatedAt,
    completedAt: s.completedAt,
  );

  static TagEntity _tagToEntity(TagsData t) => TagEntity(
    id: t.id,
    ownerId: t.ownerId,
    name: t.name,
    color: t.color,
    createdAt: t.createdAt,
    updatedAt: t.updatedAt,
  );

  static CategoryEntity _categoryToEntity(CategoriesData c) => CategoryEntity(
    id: c.id,
    ownerId: c.ownerId,
    name: c.name,
    color: c.color,
    icon: c.icon,
    isSystem: c.isSystem,
    sortOrder: c.sortOrder,
    createdAt: c.createdAt,
    updatedAt: c.updatedAt,
  );
}