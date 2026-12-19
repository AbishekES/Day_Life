// lib/domain/repositories/routine_repository.dart
// Routine repository interface

import 'package:day_life/domain/entities/routine.dart';
import 'package:day_life/domain/entities/routine_step.dart';
import 'package:day_life/domain/entities/routine_daily_status.dart';

abstract class RoutineRepository {
  Stream<List<RoutineEntity>> watchAllRoutines(String ownerId);
  Future<List<RoutineEntity>> getAllRoutines(String ownerId);
  Future<List<RoutineEntity>> getEnabledRoutines(String ownerId);
  Future<RoutineEntity?> getRoutine(String ownerId, String id);
  Future<String> createRoutine(RoutineEntity routine);
  Future<void> updateRoutine(RoutineEntity routine);
  Future<void> deleteRoutine(String ownerId, String id);

  // Steps
  Future<List<RoutineStepEntity>> getStepsForRoutine(String ownerId, String routineId);
  Future<String> createStep(RoutineStepEntity step);
  Future<void> updateStep(RoutineStepEntity step);
  Future<void> deleteStep(String ownerId, String id);
  Future<void> reorderSteps(String ownerId, String routineId, List<String> stepIds);

  // Daily Status
  Future<RoutineDailyStatusEntity?> getDailyStatus(String ownerId, String routineId, int date);
  Future<void> upsertDailyStatus(RoutineDailyStatusEntity status);
  Future<List<RoutineStepDailyStatusEntity>> getStepDailyStatuses(String ownerId, String routineId, int date);
  Future<void> upsertStepDailyStatus(RoutineStepDailyStatusEntity status);
}