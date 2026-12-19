// lib/domain/entities/routine_daily_status.dart
// Routine daily status domain entity

import 'package:equatable/equatable.dart';

class RoutineDailyStatusEntity extends Equatable {
  final String id;
  final String ownerId;
  final String routineId;
  final int date; // Local date at midnight UTC ms
  final int completedSteps;
  final int totalActiveSteps;
  final int skippedSteps;
  final int? completionPct; // 0-100, null if no active steps
  final int createdAt;
  final int updatedAt;

  const RoutineDailyStatusEntity({
    required this.id,
    required this.ownerId,
    required this.routineId,
    required this.date,
    required this.completedSteps,
    required this.totalActiveSteps,
    required this.skippedSteps,
    this.completionPct,
    required this.createdAt,
    required this.updatedAt,
  });

  bool get hasActiveSteps => totalActiveSteps > 0;
  bool get isFullyCompleted => hasActiveSteps && completedSteps == totalActiveSteps;

  @override
  List<Object?> get props => [
    id, ownerId, routineId, date,
    completedSteps, totalActiveSteps, skippedSteps,
    completionPct, createdAt, updatedAt,
  ];

  RoutineDailyStatusEntity copyWith({
    String? id,
    String? ownerId,
    String? routineId,
    int? date,
    int? completedSteps,
    int? totalActiveSteps,
    int? skippedSteps,
    int? completionPct,
    int? createdAt,
    int? updatedAt,
  }) {
    return RoutineDailyStatusEntity(
      id: id ?? this.id,
      ownerId: ownerId ?? this.ownerId,
      routineId: routineId ?? this.routineId,
      date: date ?? this.date,
      completedSteps: completedSteps ?? this.completedSteps,
      totalActiveSteps: totalActiveSteps ?? this.totalActiveSteps,
      skippedSteps: skippedSteps ?? this.skippedSteps,
      completionPct: completionPct ?? this.completionPct,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}