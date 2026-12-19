// lib/data/mappers/recurrence_mapper.dart
// Recurrence mapper

import 'package:drift/drift.dart';
import 'package:day_life/data/drift/database.dart';
import 'package:day_life/domain/entities/recurrence.dart';
import 'package:day_life/app/theme/app_enums.dart';
import 'category_mapper.dart';

class RecurrenceMapper {
  static RecurrenceSeriesEntity toEntity(
    RecurrenceSeriesData series, {
    CategoriesData? category,
  }) {
    return RecurrenceSeriesEntity(
      id: series.id,
      ownerId: series.ownerId,
      frequency: RecurrenceFrequency.fromInt(series.frequency),
      interval: series.interval,
      weekdaysMask: series.weekdaysMask,
      monthDay: series.monthDay,
      monthWeek: series.monthWeek,
      monthWeekday: series.monthWeekday,
      startDate: series.startDate,
      endDate: series.endDate,
      occurrenceCount: series.occurrenceCount,
      startTimeMinutes: series.startTimeMinutes,
      endTimeMinutes: series.endTimeMinutes,
      isAllDay: series.isAllDay,
      title: series.title,
      description: series.description,
      notes: series.notes,
      categoryId: series.categoryId,
      category: category != null ? CategoryMapper.toEntity(category) : null,
      priority: Priority.values[series.priority.clamp(0, Priority.values.length - 1)],
      createdAt: series.createdAt,
      updatedAt: series.updatedAt,
    );
  }

  static RecurrenceSeriesCompanion toCompanion(RecurrenceSeriesEntity entity) => RecurrenceSeriesCompanion(
    id: Value(entity.id),
    ownerId: Value(entity.ownerId),
    frequency: Value(entity.frequency.value),
    interval: Value(entity.interval),
    weekdaysMask: Value(entity.weekdaysMask),
    monthDay: Value(entity.monthDay),
    monthWeek: Value(entity.monthWeek),
    monthWeekday: Value(entity.monthWeekday),
    startDate: Value(entity.startDate),
    endDate: Value(entity.endDate),
    occurrenceCount: Value(entity.occurrenceCount),
    startTimeMinutes: Value(entity.startTimeMinutes),
    endTimeMinutes: Value(entity.endTimeMinutes),
    isAllDay: Value(entity.isAllDay),
    title: Value(entity.title),
    description: Value(entity.description),
    notes: Value(entity.notes),
    categoryId: Value(entity.categoryId),
    priority: Value(entity.priority.index),
    createdAt: Value(entity.createdAt),
    updatedAt: Value(entity.updatedAt),
  );

  static RecurrenceExceptionEntity toExceptionEntity(RecurrenceExceptionsData e) => RecurrenceExceptionEntity(
    id: e.id,
    ownerId: e.ownerId,
    seriesId: e.seriesId,
    occurrenceDate: e.occurrenceDate,
    isDeleted: e.isDeleted,
    title: e.title,
    description: e.description,
    notes: e.notes,
    categoryId: e.categoryId,
    priority: e.priority,
    startTimeMinutes: e.startTimeMinutes,
    endTimeMinutes: e.endTimeMinutes,
    isAllDay: e.isAllDay,
    createdAt: e.createdAt,
  );

  static RecurrenceExceptionsCompanion exceptionToCompanion(RecurrenceExceptionEntity entity) => RecurrenceExceptionsCompanion(
    id: Value(entity.id),
    ownerId: Value(entity.ownerId),
    seriesId: Value(entity.seriesId),
    occurrenceDate: Value(entity.occurrenceDate),
    isDeleted: Value(entity.isDeleted),
    title: Value(entity.title),
    description: Value(entity.description),
    notes: Value(entity.notes),
    categoryId: Value(entity.categoryId),
    priority: Value(entity.priority),
    startTimeMinutes: Value(entity.startTimeMinutes),
    endTimeMinutes: Value(entity.endTimeMinutes),
    isAllDay: Value(entity.isAllDay),
    createdAt: Value(entity.createdAt),
  );
}