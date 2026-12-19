// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'routine_dao.dart';

// ignore_for_file: type=lint
mixin _$RoutineDaoMixin on DatabaseAccessor<AppDatabase> {
  $RoutinesTable get routines => attachedDatabase.routines;
  $RoutineStepsTable get routineSteps => attachedDatabase.routineSteps;
  $RoutineDailyStatusTable get routineDailyStatus =>
      attachedDatabase.routineDailyStatus;
  $RoutineStepDailyStatusTable get routineStepDailyStatus =>
      attachedDatabase.routineStepDailyStatus;
  RoutineDaoManager get managers => RoutineDaoManager(this);
}

class RoutineDaoManager {
  final _$RoutineDaoMixin _db;
  RoutineDaoManager(this._db);
  $$RoutinesTableTableManager get routines =>
      $$RoutinesTableTableManager(_db.attachedDatabase, _db.routines);
  $$RoutineStepsTableTableManager get routineSteps =>
      $$RoutineStepsTableTableManager(_db.attachedDatabase, _db.routineSteps);
  $$RoutineDailyStatusTableTableManager get routineDailyStatus =>
      $$RoutineDailyStatusTableTableManager(
        _db.attachedDatabase,
        _db.routineDailyStatus,
      );
  $$RoutineStepDailyStatusTableTableManager get routineStepDailyStatus =>
      $$RoutineStepDailyStatusTableTableManager(
        _db.attachedDatabase,
        _db.routineStepDailyStatus,
      );
}
