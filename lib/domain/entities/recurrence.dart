// lib/domain/entities/recurrence.dart
// Recurrence domain entities

import 'package:equatable/equatable.dart';

import 'category.dart';

import 'package:day_life/app/theme/app_enums.dart';

enum RecurrenceFrequency {
  daily(0),
  weekly(1),
  monthly(2),
  custom(3);

  final int value;
  const RecurrenceFrequency(this.value);

  static RecurrenceFrequency fromInt(int value) =>
      RecurrenceFrequency.values.firstWhere(
        (e) => e.value == value,
        orElse: () => RecurrenceFrequency.daily,
      );
}

class RecurrenceSeriesEntity extends Equatable {
  final String id;
  final String ownerId;
  final RecurrenceFrequency frequency;
  final int interval;
  final int? weekdaysMask;
  final int? monthDay;
  final int? monthWeek;
  final int? monthWeekday;
  final int startDate;
  final int? endDate;
  final int? occurrenceCount;
  final int? startTimeMinutes;
  final int? endTimeMinutes;
  final bool isAllDay;
  final String title;
  final String? description;
  final String? notes;
  final String? categoryId;
  final CategoryEntity? category;
  final Priority priority;
  final int createdAt;
  final int updatedAt;

  const RecurrenceSeriesEntity({
    required this.id,
    required this.ownerId,
    required this.frequency,
    required this.interval,
    this.weekdaysMask,
    this.monthDay,
    this.monthWeek,
    this.monthWeekday,
    required this.startDate,
    this.endDate,
    this.occurrenceCount,
    this.startTimeMinutes,
    this.endTimeMinutes,
    required this.isAllDay,
    required this.title,
    this.description,
    this.notes,
    this.categoryId,
    this.category,
    required this.priority,
    required this.createdAt,
    required this.updatedAt,
  });

  List<int> get weeklyDays {
    if (weekdaysMask == null) return [];
    final days = <int>[];
    for (int i = 0; i < 7; i++) {
      if (weekdaysMask! & (1 << i) != 0) days.add(i);
    }
    return days;
  }

  RecurrenceSeriesEntity copyWith({
    String? id,
    String? ownerId,
    RecurrenceFrequency? frequency,
    int? interval,
    int? weekdaysMask,
    int? monthDay,
    int? monthWeek,
    int? monthWeekday,
    int? startDate,
    int? endDate,
    int? occurrenceCount,
    int? startTimeMinutes,
    int? endTimeMinutes,
    bool? isAllDay,
    String? title,
    String? description,
    String? notes,
    String? categoryId,
    CategoryEntity? category,
    Priority? priority,
    int? createdAt,
    int? updatedAt,
  }) {
    return RecurrenceSeriesEntity(
      id: id ?? this.id,
      ownerId: ownerId ?? this.ownerId,
      frequency: frequency ?? this.frequency,
      interval: interval ?? this.interval,
      weekdaysMask: weekdaysMask ?? this.weekdaysMask,
      monthDay: monthDay ?? this.monthDay,
      monthWeek: monthWeek ?? this.monthWeek,
      monthWeekday: monthWeekday ?? this.monthWeekday,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      occurrenceCount: occurrenceCount ?? this.occurrenceCount,
      startTimeMinutes: startTimeMinutes ?? this.startTimeMinutes,
      endTimeMinutes: endTimeMinutes ?? this.endTimeMinutes,
      isAllDay: isAllDay ?? this.isAllDay,
      title: title ?? this.title,
      description: description ?? this.description,
      notes: notes ?? this.notes,
      categoryId: categoryId ?? this.categoryId,
      category: category ?? this.category,
      priority: priority ?? this.priority,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  List<Object?> get props => [
    id,
    ownerId,
    frequency,
    interval,
    weekdaysMask,
    monthDay,
    monthWeek,
    monthWeekday,
    startDate,
    endDate,
    occurrenceCount,
    startTimeMinutes,
    endTimeMinutes,
    isAllDay,
    title,
    description,
    notes,
    categoryId,
    category,
    priority,
    createdAt,
    updatedAt,
  ];
}

class RecurrenceExceptionEntity extends Equatable {
  final String id;
  final String ownerId;
  final String seriesId;
  final int occurrenceDate;
  final bool isDeleted;
  final String? title;
  final String? description;
  final String? notes;
  final String? categoryId;
  final int? priority;
  final int? startTimeMinutes;
  final int? endTimeMinutes;
  final bool? isAllDay;
  final int createdAt;

  const RecurrenceExceptionEntity({
    required this.id,
    required this.ownerId,
    required this.seriesId,
    required this.occurrenceDate,
    required this.isDeleted,
    this.title,
    this.description,
    this.notes,
    this.categoryId,
    this.priority,
    this.startTimeMinutes,
    this.endTimeMinutes,
    this.isAllDay,
    required this.createdAt,
  });

  bool get isOverride =>
      !isDeleted &&
      (title != null ||
          description != null ||
          notes != null ||
          categoryId != null ||
          priority != null ||
          startTimeMinutes != null ||
          endTimeMinutes != null ||
          isAllDay != null);

  @override
  List<Object?> get props => [
    id,
    ownerId,
    seriesId,
    occurrenceDate,
    isDeleted,
    title,
    description,
    notes,
    categoryId,
    priority,
    startTimeMinutes,
    endTimeMinutes,
    isAllDay,
    createdAt,
  ];

  RecurrenceExceptionEntity copyWith({
    String? id,
    String? ownerId,
    String? seriesId,
    int? occurrenceDate,
    bool? isDeleted,
    String? title,
    String? description,
    String? notes,
    String? categoryId,
    int? priority,
    int? startTimeMinutes,
    int? endTimeMinutes,
    bool? isAllDay,
    int? createdAt,
  }) {
    return RecurrenceExceptionEntity(
      id: id ?? this.id,
      ownerId: ownerId ?? this.ownerId,
      seriesId: seriesId ?? this.seriesId,
      occurrenceDate: occurrenceDate ?? this.occurrenceDate,
      isDeleted: isDeleted ?? this.isDeleted,
      title: title ?? this.title,
      description: description ?? this.description,
      notes: notes ?? this.notes,
      categoryId: categoryId ?? this.categoryId,
      priority: priority ?? this.priority,
      startTimeMinutes: startTimeMinutes ?? this.startTimeMinutes,
      endTimeMinutes: endTimeMinutes ?? this.endTimeMinutes,
      isAllDay: isAllDay ?? this.isAllDay,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
