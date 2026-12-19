// lib/data/repositories/routine_repository_impl.dart
// Routine repository implementation

import 'package:day_life/data/drift/daos/routine_dao.dart';
import 'package:day_life/data/mappers/routine_mapper.dart';
import 'package:day_life/domain/entities/routine.dart';
import 'package:day_life/domain/entities/routine_step.dart';
import 'package:day_life/domain/entities/routine_daily_status.dart';
import 'package:day_life/domain/repositories/routine_repository.dart';

class RoutineRepositoryImpl implements RoutineRepository {
  final RoutineDao _dao;

  RoutineRepositoryImpl(this._dao);

  @override
  Stream<List<RoutineEntity>> watchAllRoutines(String ownerId) {
    return _dao.watchAllRoutines(ownerId).map((list) => list.map((r) => RoutineMapper.toEntity(
      r.routine,
      steps: r.steps,
    )).toList());
  }

  @override
  Future<List<RoutineEntity>> getAllRoutines(String ownerId) {
    return _dao.getAllRoutines(ownerId).then((list) => list.map((r) => RoutineMapper.toEntity(
      r.routine,
      steps: r.steps,
    )).toList());
  }

  @override
  Future<List<RoutineEntity>> getEnabledRoutines(String ownerId) {
    return _dao.getEnabledRoutines(ownerId).then((list) => list.map((r) => RoutineMapper.toEntity(
      r.routine,
      steps: r.steps,
    )).toList());
  }

  @override
  Future<RoutineEntity?> getRoutine(String ownerId, String id) {
    return _dao.getRoutine(ownerId, id).then((r) => r != null ? RoutineMapper.toEntity(
      r.routine,
      steps: r.steps,
    ) : null);
  }

  @override
  Future<String> createRoutine(RoutineEntity routine) async {
    await _dao.insertRoutine(RoutineMapper.toCompanion(routine));
    return routine.id;
  }

  @override
  Future<void> updateRoutine(RoutineEntity routine) {
    return _dao.updateRoutine(RoutineMapper.toCompanion(routine));
  }

  @override
  Future<void> deleteRoutine(String ownerId, String id) {
    return _dao.deleteRoutine(ownerId, id);
  }

  @override
  Future<List<RoutineStepEntity>> getStepsForRoutine(String ownerId, String routineId) {
    return _dao.getStepsForRoutine(ownerId, routineId)
        .then((list) => list.map(RoutineMapper.stepToEntity).toList());
  }

  @override
  Future<String> createStep(RoutineStepEntity step) async {
    await _dao.insertStep(RoutineMapper.stepToCompanion(step));
    return step.id;
  }

  @override
  Future<void> updateStep(RoutineStepEntity step) {
    return _dao.updateStep(RoutineMapper.stepToCompanion(step));
  }

  @override
  Future<void> deleteStep(String ownerId, String id) {
    return _dao.deleteStep(ownerId, id);
  }

  @override
  Future<void> reorderSteps(String ownerId, String routineId, List<String> stepIds) {
    return _dao.reorderSteps(ownerId, routineId, stepIds);
  }

  @override
  Future<RoutineDailyStatusEntity?> getDailyStatus(String ownerId, String routineId, int date) {
    return _dao.getDailyStatus(ownerId, routineId, date)
        .then((d) => d != null ? RoutineMapper.dailyStatusToEntity(d) : null);
  }

  @override
  Future<void> upsertDailyStatus(RoutineDailyStatusEntity status) {
    return _dao.upsertDailyStatus(RoutineMapper.dailyStatusToCompanion(status));
  }

  @override
  Future<List<RoutineStepDailyStatusEntity>> getStepDailyStatuses(String ownerId, String routineId, int date) {
    return _dao.getStepDailyStatuses(ownerId, routineId, date)
        .then((list) => list.map(RoutineMapper.stepDailyStatusToEntity).toList());
  }

  @override
  Future<void> upsertStepDailyStatus(RoutineStepDailyStatusEntity status) {
    return _dao.upsertStepDailyStatus(RoutineMapper.stepDailyStatusToCompanion(status));
  }
}