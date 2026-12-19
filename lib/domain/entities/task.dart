// lib/domain/entities/task.dart
// Task domain entity

import 'package:equatable/equatable.dart';
import 'subtask.dart';
import 'tag.dart';
import 'category.dart';
import 'reminder.dart';
import 'alarm.dart';
import '../../app/theme/app_enums.dart';

class TaskEntity extends Equatable {
  final String id;
  final String ownerId;
  final String title;
  final String? description;
  final String? notes;
  final String? categoryId;
  final CategoryEntity? category;
  final Priority priority;
  final TaskStatus status;
  final int date; // Local date at midnight UTC ms
  final int? startTime; // UTC ms
  final int? endTime; // UTC ms
  final bool isAllDay;
  final bool isUntimed;
  final String? recurrenceSeriesId;
  final bool recurrenceOverride;
  final int? originalDate;
  final List<SubtaskEntity> subtasks;
  final List<TagEntity> tags;
  final List<ReminderEntity> reminders;
  final List<AlarmEntity> alarms;
  final int createdAt;
  final int updatedAt;
  final int? completedAt;
  final int? skippedAt;
  final int? rescheduledAt;
  final int? archivedAt;
  final bool isArchived;
  final bool isDeleted;

  const TaskEntity({
    required this.id,
    required this.ownerId,
    required this.title,
    this.description,
    this.notes,
    this.categoryId,
    this.category,
    required this.priority,
    required this.status,
    required this.date,
    this.startTime,
    this.endTime,
    required this.isAllDay,
    required this.isUntimed,
    this.recurrenceSeriesId,
    required this.recurrenceOverride,
    this.originalDate,
    required this.subtasks,
    required this.tags,
    required this.reminders,
    required this.alarms,
    required this.createdAt,
    required this.updatedAt,
    this.completedAt,
    this.skippedAt,
    this.rescheduledAt,
    this.archivedAt,
    required this.isArchived,
    required this.isDeleted,
  });

  int get completedSubtasks => subtasks.where((s) => s.isCompleted).length;
  int get totalSubtasks => subtasks.length;
  double get subtaskProgress => totalSubtasks > 0 ? completedSubtasks / totalSubtasks : 0.0;

  bool get isTimed => startTime != null && endTime != null && !isAllDay && !isUntimed;
  bool get isOverdue {
    if (isCompleted || isSkipped || isArchived || isDeleted) return false;
    if (isUntimed) return false;
    final now = DateTime.now().millisecondsSinceEpoch;
    final effectiveEnd = endTime ?? startTime ?? date + 24 * 60 * 60 * 1000;
    return now > effectiveEnd;
  }

  bool get isCompleted => status == TaskStatus.completed;
  bool get isSkipped => status == TaskStatus.skipped;
  bool get isMissed => status == TaskStatus.missed;
  bool get isInProgress => status == TaskStatus.inProgress;
  bool get isUpcoming => status == TaskStatus.upcoming;

  @override
  List<Object?> get props => [
    id, ownerId, title, description, notes, categoryId, category,
    priority, status, date, startTime, endTime, isAllDay, isUntimed,
    recurrenceSeriesId, recurrenceOverride, originalDate,
    subtasks, tags, reminders, alarms,
    createdAt, updatedAt, completedAt, skippedAt, rescheduledAt, archivedAt,
    isArchived, isDeleted,
  ];

  TaskEntity copyWith({
    String? id,
    String? ownerId,
    String? title,
    String? description,
    String? notes,
    String? categoryId,
    CategoryEntity? category,
    Priority? priority,
    TaskStatus? status,
    int? date,
    int? startTime,
    int? endTime,
    bool? isAllDay,
    bool? isUntimed,
    String? recurrenceSeriesId,
    bool? recurrenceOverride,
    int? originalDate,
    List<SubtaskEntity>? subtasks,
    List<TagEntity>? tags,
    List<ReminderEntity>? reminders,
    List<AlarmEntity>? alarms,
    int? createdAt,
    int? updatedAt,
    int? completedAt,
    int? skippedAt,
    int? rescheduledAt,
    int? archivedAt,
    bool? isArchived,
    bool? isDeleted,
  }) {
    return TaskEntity(
      id: id ?? this.id,
      ownerId: ownerId ?? this.ownerId,
      title: title ?? this.title,
      description: description ?? this.description,
      notes: notes ?? this.notes,
      categoryId: categoryId ?? this.categoryId,
      category: category ?? this.category,
      priority: priority ?? this.priority,
      status: status ?? this.status,
      date: date ?? this.date,
      startTime: startTime ?? this.startTime,
      endTime: endTime ?? this.endTime,
      isAllDay: isAllDay ?? this.isAllDay,
      isUntimed: isUntimed ?? this.isUntimed,
      recurrenceSeriesId: recurrenceSeriesId ?? this.recurrenceSeriesId,
      recurrenceOverride: recurrenceOverride ?? this.recurrenceOverride,
      originalDate: originalDate ?? this.originalDate,
      subtasks: subtasks ?? this.subtasks,
      tags: tags ?? this.tags,
      reminders: reminders ?? this.reminders,
      alarms: alarms ?? this.alarms,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      completedAt: completedAt ?? this.completedAt,
      skippedAt: skippedAt ?? this.skippedAt,
      rescheduledAt: rescheduledAt ?? this.rescheduledAt,
      archivedAt: archivedAt ?? this.archivedAt,
      isArchived: isArchived ?? this.isArchived,
      isDeleted: isDeleted ?? this.isDeleted,
    );
  }
}