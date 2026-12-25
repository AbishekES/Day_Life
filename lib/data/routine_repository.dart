import 'package:drift/drift.dart' show Value;

import '../database/app_database.dart';
import '../utils/date_utils.dart';

/// Domain operations for routines (habits) and their daily instances.
class RoutineRepository {
  RoutineRepository(this.db);

  final AppDatabase db;

  Stream<List<Routine>> watchAll() => db.watchRoutines();

  Future<List<Routine>> getAll() => db.getRoutines();

  Future<Routine> get(int id) => db.getRoutine(id);

  Future<int> create({
    required String name,
    String icon = 'star',
    String scheduleType = 'daily',
    List<int> days = const [],
    int timeOfDay = 8 * 60,
    String? note,
    bool enabled = true,
  }) {
    final now = DateTime.now().millisecondsSinceEpoch;
    // For monthly schedules the "day list" holds days of month instead.
    final daysCsv =
        scheduleType == 'monthly' ? days.join(',') : _dayMask(scheduleType, days);
    return db.insertRoutine(RoutinesCompanion.insert(
      name: name,
      icon: Value(icon),
      scheduleType: Value(scheduleType),
      daysOfWeek: Value(daysCsv),
      timeOfDay: Value(timeOfDay),
      note: Value(note),
      enabled: Value(enabled),
      createdAt: now,
    ));
  }

  static String _dayMask(String scheduleType, List<int> days) {
    if (scheduleType == 'daily') return '';
    return days.join(',');
  }

  Future<void> update({
    required int id,
    String? name,
    String? icon,
    String? scheduleType,
    List<int>? days,
    int? timeOfDay,
    String? note,
    bool? enabled,
  }) async {
    final row = await db.getRoutine(id);
    final type = scheduleType ?? row.scheduleType;
    final daysCsv = days != null ? days.join(',') : row.daysOfWeek;
    await db.updateRoutine(RoutinesCompanion(
      id: Value(id),
      name: Value(name ?? row.name),
      icon: Value(icon ?? row.icon),
      scheduleType: Value(type),
      daysOfWeek: Value(daysCsv),
      timeOfDay: Value(timeOfDay ?? row.timeOfDay),
      note: Value(note ?? row.note),
      enabled: Value(enabled ?? row.enabled),
      createdAt: Value(row.createdAt),
      updatedAt: Value(DateTime.now().millisecondsSinceEpoch),
    ));
    // Day masks can no longer be represented, so instances are left as-is.
  }

  Future<void> remove(int id) => db.deleteRoutine(id);

  /// Instances of every routine scheduled for [compactDate], joined to the
  /// owning routine.
  Future<List<JoinedInstance>> forDate(int compactDate) =>
      db.instancesForDate(compactDate);

  /// Makes sure a daily/weekly/monthly routine has an instance for
  /// [compactDate] (no-op when the day is not in its schedule).
  Future<void> ensureInstanceFor(Routine r, int compactDate) async {
    if (!r.enabled) return;
    switch (r.scheduleType) {
      case 'daily':
        break;
      case 'weekly':
        if (!_dayMatches(r.daysOfWeek, DateUtils.fromCompact(compactDate).weekday)) {
          return;
        }
        break;
      case 'monthly':
        if (!_dayMatches(r.daysOfWeek, compactDate % 100)) {
          return;
        }
        break;
      default:
        return;
    }
    final existing = await db.getRoutineInstances(r.id, compactDate);
    if (existing.isNotEmpty) return;
    await db.insertRoutineInstance(RoutineInstancesCompanion.insert(
      routineId: r.id,
      date: compactDate,
      completed: const Value(false),
      notes: const Value(''),
    ));
  }

  /// Ensures today's instances exist for every enabled routine.
  Future<void> ensureToday() async {
    final today = DateUtils.compactToday();
    for (final r in await db.getRoutines()) {
      await ensureInstanceFor(r, today);
    }
  }

  static bool _dayMatches(String csv, int day) {
    if (csv.isEmpty) return true;
    return csv
        .split(',')
        .map((e) => int.tryParse(e.trim()) ?? -1)
        .contains(day);
  }

  Future<RoutineInstance> getInstance(int instanceId) async =>
      (await (db.select(db.routineInstances)
                ..where((t) => t.id.equals(instanceId)))
              .get())
          .first;

  Future<bool> toggleInstance(int instanceId) async {
    final row = await getInstance(instanceId);
    final next = !row.completed;
    await (db.update(db.routineInstances)
          ..where((t) => t.id.equals(instanceId)))
        .write(RoutineInstancesCompanion(completed: Value(next)));
    return next;
  }
}
