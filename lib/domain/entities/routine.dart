// lib/domain/entities/routine.dart
// Routine domain entity

import 'package:equatable/equatable.dart';

import 'routine_step.dart';
import 'routine_daily_status.dart';
import '../../app/theme/app_enums.dart';

class RoutineEntity extends Equatable {
  final String id;
  final String ownerId;
  final String name;
  final RoutineType type;
  final int? color;
  final String? icon;
  final int startTimeMinutes; // Minutes from midnight
  final int endTimeMinutes; // Minutes from midnight
  final int weekdaysMask; // Bitmask Mon-Sun
  final bool isEnabled;
  final int sortOrder;
  final List<RoutineStepEntity> steps;
  final RoutineDailyStatusEntity? todayStatus;
  final int createdAt;
  final int updatedAt;

  const RoutineEntity({
    required this.id,
    required this.ownerId,
    required this.name,
    required this.type,
    this.color,
    this.icon,
    required this.startTimeMinutes,
    required this.endTimeMinutes,
    required this.weekdaysMask,
    required this.isEnabled,
    required this.sortOrder,
    required this.steps,
    this.todayStatus,
    required this.createdAt,
    required this.updatedAt,
  });

  int get activeStepsCount => steps.where((s) => s.isEnabled).length;
  int get completedStepsCount => todayStatus?.completedSteps ?? 0;
  int get skippedStepsCount => todayStatus?.skippedSteps ?? 0;
  int? get completionPct => todayStatus?.completionPct;

  bool get isActiveToday {
    final now = DateTime.now();
    final weekday = now.weekday - 1; // 0=Mon..6=Sun
    return isEnabled && (weekdaysMask & (1 << weekday)) != 0;
  }

  List<int> get activeWeekdays {
    final days = <int>[];
    for (int i = 0; i < 7; i++) {
      if (weekdaysMask & (1 << i) != 0) days.add(i);
    }
    return days;
  }

  @override
  List<Object?> get props => [
    id,
    ownerId,
    name,
    type,
    color,
    icon,
    startTimeMinutes,
    endTimeMinutes,
    weekdaysMask,
    isEnabled,
    sortOrder,
    steps,
    todayStatus,
    createdAt,
    updatedAt,
  ];

  RoutineEntity copyWith({
    String? id,
    String? ownerId,
    String? name,
    RoutineType? type,
    int? color,
    String? icon,
    int? startTimeMinutes,
    int? endTimeMinutes,
    int? weekdaysMask,
    bool? isEnabled,
    int? sortOrder,
    List<RoutineStepEntity>? steps,
    RoutineDailyStatusEntity? todayStatus,
    int? createdAt,
    int? updatedAt,
  }) {
    return RoutineEntity(
      id: id ?? this.id,
      ownerId: ownerId ?? this.ownerId,
      name: name ?? this.name,
      type: type ?? this.type,
      color: color ?? this.color,
      icon: icon ?? this.icon,
      startTimeMinutes: startTimeMinutes ?? this.startTimeMinutes,
      endTimeMinutes: endTimeMinutes ?? this.endTimeMinutes,
      weekdaysMask: weekdaysMask ?? this.weekdaysMask,
      isEnabled: isEnabled ?? this.isEnabled,
      sortOrder: sortOrder ?? this.sortOrder,
      steps: steps ?? this.steps,
      todayStatus: todayStatus ?? this.todayStatus,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
