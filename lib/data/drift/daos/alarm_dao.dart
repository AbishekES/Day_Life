// lib/data/drift/daos/alarm_dao.dart
// Alarm DAO

import 'package:drift/drift.dart';

import '../database.dart';
import '../tables/alarms.dart';
import '../tables/tasks.dart';

part 'alarm_dao.g.dart';

@DriftAccessor(tables: [Alarms, Tasks])
class AlarmDao extends DatabaseAccessor<AppDatabase> with _$AlarmDaoMixin {
  AlarmDao(super.db);

  // Watch upcoming alarms for owner
  Stream<List<AlarmWithTask>> watchUpcomingAlarms(
    String ownerId, {
    int limit = 50,
  }) {
    final now = DateTime.now().millisecondsSinceEpoch;
    final query = select(alarms)
      ..where(
        (a) =>
            a.ownerId.equals(ownerId) &
            a.isEnabled.equals(true) &
            a.status.equals(0) // scheduled
            &
            a.triggerAt.isBiggerOrEqualValue(now),
      )
      ..orderBy([(a) => OrderingTerm(expression: a.triggerAt)])
      ..limit(limit);
    return query.watch().asyncMap(
      (rows) => Future.wait(rows.map(_enrichAlarm)),
    );
  }

  // Get alarms for a task
  Future<List<Alarm>> getAlarmsForTask(String ownerId, String taskId) {
    return (select(
      alarms,
    )..where((a) => a.ownerId.equals(ownerId) & a.taskId.equals(taskId))).get();
  }

  // Get standalone alarms (no task)
  Future<List<Alarm>> getStandaloneAlarms(String ownerId) {
    return (select(
      alarms,
    )..where((a) => a.ownerId.equals(ownerId) & a.taskId.isNull())).get();
  }

  // Get alarm by ID
  Future<Alarm?> getAlarm(String ownerId, String id) {
    return (select(alarms)
          ..where((a) => a.ownerId.equals(ownerId) & a.id.equals(id)))
        .getSingleOrNull();
  }

  // Insert alarm
  Future<int> insertAlarm(AlarmsCompanion alarm) async {
    await _requireOwnedTask(alarm.ownerId.value, alarm.taskId.value);
    return into(alarms).insert(alarm);
  }

  // Update alarm
  Future<bool> updateAlarm(AlarmsCompanion alarm) async {
    final id = alarm.id.value;
    final ownerId = alarm.ownerId.value;
    final existing =
        await (select(alarms)
              ..where((row) => row.id.equals(id) & row.ownerId.equals(ownerId)))
            .getSingleOrNull();
    if (existing == null) return false;
    await _requireOwnedTask(
      ownerId,
      alarm.taskId.present ? alarm.taskId.value : existing.taskId,
    );
    final changed =
        await (update(alarms)
              ..where((row) => row.id.equals(id) & row.ownerId.equals(ownerId)))
            .write(alarm);
    return changed > 0;
  }

  // Update alarm status
  Future<int> updateAlarmStatus(
    String ownerId,
    String id,
    int status,
    int timestamp,
  ) {
    return (update(
      alarms,
    )..where((a) => a.ownerId.equals(ownerId) & a.id.equals(id))).write(
      AlarmsCompanion(status: Value(status), updatedAt: Value(timestamp)),
    );
  }

  // Increment snooze count
  Future<int> incrementSnoozeCount(String ownerId, String id, int timestamp) {
    return (update(
      alarms,
    )..where((a) => a.ownerId.equals(ownerId) & a.id.equals(id))).write(
      AlarmsCompanion.custom(
        snoozeCount: const CustomExpression<int>('snooze_count + 1'),
        updatedAt: Variable<int>(timestamp),
      ),
    );
  }

  // Cancel alarm
  Future<int> cancelAlarm(String ownerId, String id, int timestamp) {
    return (update(
      alarms,
    )..where((a) => a.ownerId.equals(ownerId) & a.id.equals(id))).write(
      AlarmsCompanion(status: const Value(4), updatedAt: Value(timestamp)),
    );
  }

  // Delete alarm
  Future<int> deleteAlarm(String ownerId, String id) {
    return (delete(
      alarms,
    )..where((a) => a.ownerId.equals(ownerId) & a.id.equals(id))).go();
  }

  // Get all enabled alarms for rescheduling
  Future<List<Alarm>> getAllEnabledAlarms(String ownerId) {
    return (select(alarms)..where(
          (a) =>
              a.ownerId.equals(ownerId) &
              a.isEnabled.equals(true) &
              a.status.isIn([0, 2]),
        ))
        .get();
  }

  Future<AlarmWithTask> _enrichAlarm(Alarm alarm) async {
    final task = alarm.taskId != null
        ? await (select(tasks)..where(
                (t) =>
                    t.ownerId.equals(alarm.ownerId) &
                    t.id.equals(alarm.taskId!),
              ))
              .getSingleOrNull()
        : null;
    return (alarm: alarm, task: task);
  }

  Future<void> _requireOwnedTask(String ownerId, String? taskId) async {
    if (taskId == null) return;
    final parent =
        await (select(tasks)..where(
              (task) => task.ownerId.equals(ownerId) & task.id.equals(taskId),
            ))
            .getSingleOrNull();
    if (parent == null) {
      throw StateError('Alarm task must belong to the alarm owner.');
    }
  }
}

typedef Alarm = AlarmsData;
typedef AlarmWithTask = ({Alarm alarm, Task? task});
typedef Task = TasksData;
