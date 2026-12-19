// lib/domain/entities/routine_step.dart
// Routine step domain entity

import 'package:equatable/equatable.dart';

enum RoutineStepStatus {
  pending(0),
  completed(1),
  skipped(2),
  disabled(3);

  final int value;
  const RoutineStepStatus(this.value);

  static RoutineStepStatus fromInt(int value) =>
      RoutineStepStatus.values.firstWhere(
        (e) => e.value == value,
        orElse: () => RoutineStepStatus.pending,
      );
}

class RoutineStepEntity extends Equatable {
  final String id;
  final String ownerId;
  final String routineId;
  final String title;
  final String? description;
  final int estimatedMinutes;
  final bool isEnabled;
  final int sortOrder;
  final int createdAt;
  final int updatedAt;

  const RoutineStepEntity({
    required this.id,
    required this.ownerId,
    required this.routineId,
    required this.title,
    this.description,
    required this.estimatedMinutes,
    required this.isEnabled,
    required this.sortOrder,
    required this.createdAt,
    required this.updatedAt,
  });

  int get durationMinutes => estimatedMinutes;

  @override
  List<Object?> get props => [
    id,
    ownerId,
    routineId,
    title,
    description,
    estimatedMinutes,
    isEnabled,
    sortOrder,
    createdAt,
    updatedAt,
  ];

  RoutineStepEntity copyWith({
    String? id,
    String? ownerId,
    String? routineId,
    String? title,
    String? description,
    int? estimatedMinutes,
    bool? isEnabled,
    int? sortOrder,
    int? createdAt,
    int? updatedAt,
  }) {
    return RoutineStepEntity(
      id: id ?? this.id,
      ownerId: ownerId ?? this.ownerId,
      routineId: routineId ?? this.routineId,
      title: title ?? this.title,
      description: description ?? this.description,
      estimatedMinutes: estimatedMinutes ?? this.estimatedMinutes,
      isEnabled: isEnabled ?? this.isEnabled,
      sortOrder: sortOrder ?? this.sortOrder,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}

class RoutineStepDailyStatusEntity extends Equatable {
  final String id;
  final String ownerId;
  final String stepId;
  final int date; // Local date at midnight UTC ms
  final RoutineStepStatus status;
  final int? completedAt;
  final int createdAt;
  final int updatedAt;

  const RoutineStepDailyStatusEntity({
    required this.id,
    required this.ownerId,
    required this.stepId,
    required this.date,
    required this.status,
    this.completedAt,
    required this.createdAt,
    required this.updatedAt,
  });

  bool get isCompleted => status == RoutineStepStatus.completed;
  bool get isSkipped => status == RoutineStepStatus.skipped;
  bool get isDisabled => status == RoutineStepStatus.disabled;

  @override
  List<Object?> get props => [
    id,
    ownerId,
    stepId,
    date,
    status,
    completedAt,
    createdAt,
    updatedAt,
  ];

  RoutineStepDailyStatusEntity copyWith({
    String? id,
    String? ownerId,
    String? stepId,
    int? date,
    RoutineStepStatus? status,
    int? completedAt,
    int? createdAt,
    int? updatedAt,
  }) {
    return RoutineStepDailyStatusEntity(
      id: id ?? this.id,
      ownerId: ownerId ?? this.ownerId,
      stepId: stepId ?? this.stepId,
      date: date ?? this.date,
      status: status ?? this.status,
      completedAt: completedAt ?? this.completedAt,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
