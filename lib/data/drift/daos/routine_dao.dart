// lib/data/drift/daos/routine_dao.dart
// Routine DAO

import 'package:drift/drift.dart';

import '../database.dart';
import '../tables/routines.dart';
import '../tables/routine_steps.dart';
import '../tables/routine_daily_status.dart';
import '../tables/routine_step_daily_status.dart';

part 'routine_dao.g.dart';

@DriftAccessor(
  tables: [Routines, RoutineSteps, RoutineDailyStatus, RoutineStepDailyStatus],
)
class RoutineDao extends DatabaseAccessor<AppDatabase> with _$RoutineDaoMixin {
  RoutineDao(super.db);

  // Watch all routines for owner
  Stream<List<RoutineWithSteps>> watchAllRoutines(String ownerId) {
    return (select(routines)
          ..where((r) => r.ownerId.equals(ownerId))
          ..orderBy([(r) => OrderingTerm(expression: r.sortOrder)]))
        .watch()
        .asyncMap((rows) => Future.wait(rows.map(_enrichRoutine)));
  }

  // Get all routines for owner
  Future<List<RoutineWithSteps>> getAllRoutines(String ownerId) {
    return (select(routines)
          ..where((r) => r.ownerId.equals(ownerId))
          ..orderBy([(r) => OrderingTerm(expression: r.sortOrder)]))
        .get()
        .then((rows) => Future.wait(rows.map(_enrichRoutine)));
  }

  // Get enabled routines for owner
  Future<List<RoutineWithSteps>> getEnabledRoutines(String ownerId) {
    return (select(routines)
          ..where((r) => r.ownerId.equals(ownerId) & r.isEnabled.equals(true))
          ..orderBy([(r) => OrderingTerm(expression: r.sortOrder)]))
        .get()
        .then((rows) => Future.wait(rows.map(_enrichRoutine)));
  }

  // Get routine by ID
  Future<RoutineWithSteps?> getRoutine(String ownerId, String id) {
    return (select(routines)
          ..where((r) => r.ownerId.equals(ownerId) & r.id.equals(id)))
        .getSingleOrNull()
        .then((r) => r != null ? _enrichRoutine(r) : null);
  }

  // Insert routine
  Future<int> insertRoutine(RoutinesCompanion routine) =>
      into(routines).insert(routine);

  // Update routine
  Future<bool> updateRoutine(RoutinesCompanion routine) async {
    final changed =
        await (update(routines)..where(
              (row) =>
                  row.id.equals(routine.id.value) &
                  row.ownerId.equals(routine.ownerId.value),
            ))
            .write(routine);
    return changed > 0;
  }

  // Delete routine
  Future<int> deleteRoutine(String ownerId, String id) {
    return (delete(
      routines,
    )..where((r) => r.ownerId.equals(ownerId) & r.id.equals(id))).go();
  }

  // ============================================================
  // ROUTINE STEPS
  // ============================================================

  Future<List<RoutineStepsData>> getStepsForRoutine(
    String ownerId,
    String routineId,
  ) {
    return (select(routineSteps)
          ..where(
            (s) => s.ownerId.equals(ownerId) & s.routineId.equals(routineId),
          )
          ..orderBy([(s) => OrderingTerm(expression: s.sortOrder)]))
        .get();
  }

  Future<int> insertStep(RoutineStepsCompanion step) async {
    await _requireOwnedRoutine(step.ownerId.value, step.routineId.value);
    return into(routineSteps).insert(step);
  }

  Future<bool> updateStep(RoutineStepsCompanion step) async {
    final ownerId = step.ownerId.value;
    await _requireOwnedRoutine(ownerId, step.routineId.value);
    final changed =
        await (update(routineSteps)..where(
              (row) =>
                  row.id.equals(step.id.value) & row.ownerId.equals(ownerId),
            ))
            .write(step);
    return changed > 0;
  }

  Future<int> deleteStep(String ownerId, String id) => (delete(
    routineSteps,
  )..where((s) => s.ownerId.equals(ownerId) & s.id.equals(id))).go();

  Future<void> reorderSteps(
    String ownerId,
    String routineId,
    List<String> stepIds,
  ) {
    return transaction(() async {
      for (int i = 0; i < stepIds.length; i++) {
        await (update(routineSteps)..where(
              (s) =>
                  s.ownerId.equals(ownerId) &
                  s.routineId.equals(routineId) &
                  s.id.equals(stepIds[i]),
            ))
            .write(RoutineStepsCompanion(sortOrder: Value(i)));
      }
    });
  }

  // ============================================================
  // DAILY STATUS
  // ============================================================

  Future<RoutineDailyStatusData?> getDailyStatus(
    String ownerId,
    String routineId,
    int date,
  ) {
    return (select(attachedDatabase.routineDailyStatus)..where(
          (d) =>
              d.ownerId.equals(ownerId) &
              d.routineId.equals(routineId) &
              d.date.equals(date),
        ))
        .getSingleOrNull();
  }

  Future<void> upsertDailyStatus(RoutineDailyStatusCompanion status) async {
    final ownerId = status.ownerId.value;
    await _requireOwnedRoutine(ownerId, status.routineId.value);
    final existing = await (select(
      attachedDatabase.routineDailyStatus,
    )..where((row) => row.id.equals(status.id.value))).getSingleOrNull();
    if (existing != null && existing.ownerId != ownerId) {
      throw StateError('Routine status ID belongs to another owner.');
    }
    await into(attachedDatabase.routineDailyStatus)
        .insertOnConflictUpdate(status);
  }

  Future<List<RoutineStepDailyStatusData>> getStepDailyStatuses(
    String ownerId,
    String routineId,
    int date,
  ) async {
    final steps = await getStepsForRoutine(ownerId, routineId);
    if (steps.isEmpty) return const [];
    final stepIds = steps.map((step) => step.id).toList();
    return (select(attachedDatabase.routineStepDailyStatus)..where(
          (status) =>
              status.ownerId.equals(ownerId) &
              status.date.equals(date) &
              status.stepId.isIn(stepIds),
        ))
        .get();
  }

  Future<void> upsertStepDailyStatus(
    RoutineStepDailyStatusCompanion status,
  ) async {
    final ownerId = status.ownerId.value;
    await _requireOwnedStep(ownerId, status.stepId.value);
    final existing = await (select(
      attachedDatabase.routineStepDailyStatus,
    )..where((row) => row.id.equals(status.id.value))).getSingleOrNull();
    if (existing != null && existing.ownerId != ownerId) {
      throw StateError('Routine step status ID belongs to another owner.');
    }
    await into(attachedDatabase.routineStepDailyStatus)
        .insertOnConflictUpdate(status);
  }

  Future<RoutineWithSteps> _enrichRoutine(RoutinesData routine) async {
    final steps = await getStepsForRoutine(routine.ownerId, routine.id);
    return (routine: routine, steps: steps);
  }

  Future<void> _requireOwnedRoutine(String ownerId, String routineId) async {
    final parent =
        await (select(routines)..where(
              (row) => row.ownerId.equals(ownerId) & row.id.equals(routineId),
            ))
            .getSingleOrNull();
    if (parent == null) {
      throw StateError('Routine parent must belong to the child owner.');
    }
  }

  Future<void> _requireOwnedStep(String ownerId, String stepId) async {
    final parent =
        await (select(routineSteps)..where(
              (row) => row.ownerId.equals(ownerId) & row.id.equals(stepId),
            ))
            .getSingleOrNull();
    if (parent == null) {
      throw StateError('Routine step must belong to the status owner.');
    }
  }
}

typedef RoutineWithSteps = ({
  RoutinesData routine,
  List<RoutineStepsData> steps,
});
