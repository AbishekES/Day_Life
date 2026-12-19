// lib/data/mappers/routine_mapper.dart
// Routine mapper

import 'package:drift/drift.dart';
import 'package:day_life/data/drift/database.dart';
import 'package:day_life/domain/entities/routine.dart';
import 'package:day_life/domain/entities/routine_step.dart';
import 'package:day_life/domain/entities/routine_daily_status.dart';
import 'package:day_life/app/theme/app_enums.dart';

class RoutineMapper {
  static RoutineEntity toEntity(
    RoutinesData routine, {
    List<RoutineStepsData> steps = const [],
    RoutineDailyStatusData? todayStatus,
  }) {
    return RoutineEntity(
      id: routine.id,
      ownerId: routine.ownerId,
      name: routine.name,
      type: RoutineType.values[routine.type.clamp(0, RoutineType.values.length - 1)],
      color: routine.color,
      icon: routine.icon,
      startTimeMinutes: routine.startTimeMinutes,
      endTimeMinutes: routine.endTimeMinutes,
      weekdaysMask: routine.weekdaysMask,
      isEnabled: routine.isEnabled,
      sortOrder: routine.sortOrder,
      steps: steps.map(_stepToEntity).toList(),
      todayStatus: todayStatus != null ? dailyStatusToEntity(todayStatus) : null,
      createdAt: routine.createdAt,
      updatedAt: routine.updatedAt,
    );
  }

  static RoutinesCompanion toCompanion(RoutineEntity entity) => RoutinesCompanion(
    id: Value(entity.id),
    ownerId: Value(entity.ownerId),
    name: Value(entity.name),
    type: Value(entity.type.index),
    color: Value(entity.color),
    icon: Value(entity.icon),
    startTimeMinutes: Value(entity.startTimeMinutes),
    endTimeMinutes: Value(entity.endTimeMinutes),
    weekdaysMask: Value(entity.weekdaysMask),
    isEnabled: Value(entity.isEnabled),
    sortOrder: Value(entity.sortOrder),
    createdAt: Value(entity.createdAt),
    updatedAt: Value(entity.updatedAt),
  );

  static RoutineStepEntity _stepToEntity(RoutineStepsData s) => RoutineStepEntity(
    id: s.id,
    ownerId: s.ownerId,
    routineId: s.routineId,
    title: s.title,
    description: s.description,
    estimatedMinutes: s.estimatedMinutes,
    isEnabled: s.isEnabled,
    sortOrder: s.sortOrder,
    createdAt: s.createdAt,
    updatedAt: s.updatedAt,
  );

  static RoutineStepEntity stepToEntity(RoutineStepsData s) =>
      _stepToEntity(s);

  static RoutineStepsCompanion stepToCompanion(RoutineStepEntity entity) => RoutineStepsCompanion(
    id: Value(entity.id),
    ownerId: Value(entity.ownerId),
    routineId: Value(entity.routineId),
    title: Value(entity.title),
    description: Value(entity.description),
    estimatedMinutes: Value(entity.estimatedMinutes),
    isEnabled: Value(entity.isEnabled),
    sortOrder: Value(entity.sortOrder),
    createdAt: Value(entity.createdAt),
    updatedAt: Value(entity.updatedAt),
  );

  static RoutineDailyStatusEntity dailyStatusToEntity(RoutineDailyStatusData d) => RoutineDailyStatusEntity(
    id: d.id,
    ownerId: d.ownerId,
    routineId: d.routineId,
    date: d.date,
    completedSteps: d.completedSteps,
    totalActiveSteps: d.totalActiveSteps,
    skippedSteps: d.skippedSteps,
    completionPct: d.completionPct,
    createdAt: d.createdAt,
    updatedAt: d.updatedAt,
  );

  static RoutineDailyStatusCompanion dailyStatusToCompanion(RoutineDailyStatusEntity entity) => RoutineDailyStatusCompanion(
    id: Value(entity.id),
    ownerId: Value(entity.ownerId),
    routineId: Value(entity.routineId),
    date: Value(entity.date),
    completedSteps: Value(entity.completedSteps),
    totalActiveSteps: Value(entity.totalActiveSteps),
    skippedSteps: Value(entity.skippedSteps),
    completionPct: Value(entity.completionPct),
    createdAt: Value(entity.createdAt),
    updatedAt: Value(entity.updatedAt),
  );

  static RoutineStepDailyStatusEntity stepDailyStatusToEntity(RoutineStepDailyStatusData d) => RoutineStepDailyStatusEntity(
    id: d.id,
    ownerId: d.ownerId,
    stepId: d.stepId,
    date: d.date,
    status: RoutineStepStatus.fromInt(d.status),
    completedAt: d.completedAt,
    createdAt: d.createdAt,
    updatedAt: d.updatedAt,
  );

  static RoutineStepDailyStatusCompanion stepDailyStatusToCompanion(RoutineStepDailyStatusEntity entity) => RoutineStepDailyStatusCompanion(
    id: Value(entity.id),
    ownerId: Value(entity.ownerId),
    stepId: Value(entity.stepId),
    date: Value(entity.date),
    status: Value(entity.status.value),
    completedAt: Value(entity.completedAt),
    createdAt: Value(entity.createdAt),
    updatedAt: Value(entity.updatedAt),
  );
}