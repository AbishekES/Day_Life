import 'package:drift/drift.dart' show InsertMode, Value;
import 'package:supabase_flutter/supabase_flutter.dart'
    show SupabaseClient;

import '../config/supabase_config.dart';
import '../database/app_database.dart';

/// Two-way cloud sync to Supabase.
///
/// When the build has no Supabase credentials
/// ([SupabaseConfig.isConfigured] == false) every method is a no-op and the
/// app runs fully offline. Sync assumes the Supabase project exposes tables
/// `tasks`, `routines`, `routine_instances`, `events`, `reminders`
/// (id-scoped by the local row id) with RLS restricting rows to
/// `auth.uid()`.
///
/// Merge model: last-write-wins on `updated_at`. A remote row is written to
/// the local database when it does not exist locally, or when its
/// `updated_at` is strictly newer than the local row's. [Routine instances]
/// carry no timestamp, so remote instance rows are always upserted.
/// Deletions are not propagated in V1 (documented limitation).
class SyncService {
  SyncService(this.db);

  final AppDatabase db;

  bool _busy = false;
  String? _lastResult;
  DateTime? _lastSync;

  bool get enabled => SupabaseConfig.isConfigured;
  bool get isBusy => _busy;
  String? get lastResult => _lastResult;
  DateTime? get lastSync => _lastSync;

  /// Pushes every local row to the matching Supabase table (upsert by id).
  Future<void> pushAll() async {
    if (!enabled || _busy) return;
    _busy = true;
    try {
      final client = SupabaseConfig.client;
      final user = client.auth.currentUser;
      if (user == null) {
        _lastResult = 'Not signed in — sign in to sync.';
        return;
      }

      await client.from('tasks').upsert([
        for (final t in await db.getTasks())
          {
            'id': t.id,
            'title': t.title,
            'description': t.description,
            'due_at': t.dueAt,
            'priority': t.priority,
            'completed': t.completed,
            'category': t.category,
            'created_at': t.createdAt,
            'updated_at': t.updatedAt,
          },
      ], onConflict: 'id');

      await client.from('routines').upsert([
        for (final r in await db.getRoutines())
          {
            'id': r.id,
            'name': r.name,
            'icon': r.icon,
            'schedule_type': r.scheduleType,
            'days_of_week': r.daysOfWeek,
            'time_of_day': r.timeOfDay,
            'note': r.note,
            'enabled': r.enabled,
            'created_at': r.createdAt,
            'updated_at': r.updatedAt,
          },
      ], onConflict: 'id');

      final instances = await db.select(db.routineInstances).get();
      await client.from('routine_instances').upsert([
        for (final i in instances)
          {
            'id': i.id,
            'routine_id': i.routineId,
            'date': i.date,
            'completed': i.completed,
            'notes': i.notes,
          },
      ], onConflict: 'id');

      final now = DateTime.now().millisecondsSinceEpoch;
      final events = await db.getEventsBetween(0, now + 10 * 365 * 86400000);
      await client.from('events').upsert([
        for (final e in events)
          {
            'id': e.id,
            'title': e.title,
            'location': e.location,
            'start_at': e.startAt,
            'end_at': e.endAt,
            'all_day': e.allDay,
            'color': e.color,
            'created_at': e.createdAt,
            'updated_at': e.updatedAt,
          },
      ], onConflict: 'id');

      await client.from('reminders').upsert([
        for (final m in await db.getReminders())
          {
            'id': m.id,
            'title': m.title,
            'fire_at': m.fireAt,
            'task_id': m.taskId,
            'channel': m.channel,
            'fired': m.fired,
            'created_at': m.createdAt,
            'updated_at': m.updatedAt,
          },
      ], onConflict: 'id');

      _lastSync = DateTime.now();
      _lastResult = 'Everything is up to date.';
    } catch (e) {
      _lastResult = 'Sync failed ($e). You are still in offline mode.';
    } finally {
      _busy = false;
    }
  }

  /// Pulls cloud rows into the local database (last-write-wins).
  Future<void> pullAll() async {
    if (!enabled || _busy) return;
    _busy = true;
    try {
      final client = SupabaseConfig.client;
      final user = client.auth.currentUser;
      if (user == null) {
        _lastResult = 'Not signed in — sign in to sync.';
        return;
      }

      var pulled = 0;
      pulled += await _pull(client, 'tasks');
      pulled += await _pull(client, 'routines');
      pulled += await _pull(client, 'routine_instances');
      pulled += await _pull(client, 'events');
      pulled += await _pull(client, 'reminders');

      _lastSync = DateTime.now();
      _lastResult = pulled == 0
          ? 'Everything is up to date.'
          : 'Pulled $pulled row${pulled == 1 ? '' : 's'} from cloud.';
    } catch (e) {
      _lastResult = 'Sync failed ($e). You are still in offline mode.';
    } finally {
      _busy = false;
    }
  }

  Future<int> _pull(SupabaseClient client, String table) async {
    // select() without .count() resolves to the rows directly
    // (PostgrestList == List<Map<String, dynamic>>).
    final rows = await client.from(table).select().limit(2000);
    return applyRemoteRows(
        table, rows.map((r) => Map<String, dynamic>.from(r)).toList());
  }

  /// Merges remote rows (Supabase snake_case shape) into the local database.
  /// Returns the number of rows written.
  ///
  /// Public so the merge logic can be unit-tested without Supabase.
  Future<int> applyRemoteRows(String table, List<Map<String, dynamic>> rows) {
    switch (table) {
      case 'tasks':
        return _mergeTimestamped(_taskTimestamps(), rows, _writeTask);
      case 'routines':
        return _mergeTimestamped(_routineTimestamps(), rows, _writeRoutine);
      case 'events':
        return _mergeTimestamped(_eventTimestamps(), rows, _writeEvent);
      case 'reminders':
        return _mergeTimestamped(_reminderTimestamps(), rows, _writeReminder);
      case 'routine_instances':
        return _mergeInstances(rows);
      default:
        throw ArgumentError.value(table, 'table', 'unknown sync table');
    }
  }

  // ---- Local id -> updatedAt snapshots ----

  Future<Map<int, int>> _taskTimestamps() async =>
      {for (final t in await db.getTasks()) t.id: t.updatedAt};

  Future<Map<int, int>> _routineTimestamps() async =>
      {for (final r in await db.getRoutines()) r.id: r.updatedAt};

  Future<Map<int, int>> _eventTimestamps() async {
    final now = DateTime.now().millisecondsSinceEpoch;
    final all = await db.getEventsBetween(0, now + 10 * 365 * 86400000);
    return {for (final e in all) e.id: e.updatedAt};
  }

  Future<Map<int, int>> _reminderTimestamps() async =>
      {for (final m in await db.getReminders()) m.id: m.updatedAt};

  /// Last-write-wins merge: only writes rows that are new locally or
  /// strictly newer than the local copy.
  Future<int> _mergeTimestamped(
    Future<Map<int, int>> local,
    List<Map<String, dynamic>> rows,
    Future<void> Function(Map<String, dynamic> row, int updatedAt) write,
  ) async {
    final localMap = await local;
    var written = 0;
    for (final row in rows) {
      final id = _int(row, 'id');
      if (id == null) continue;
      final remoteUpdated = _int(row, 'updated_at') ?? 0;
      final localUpdated = localMap[id];
      if (localUpdated != null && remoteUpdated <= localUpdated) continue;
      await write(row, remoteUpdated);
      written++;
    }
    return written;
  }

  /// Instances carry no timestamp — remote rows are always upserted.
  Future<int> _mergeInstances(List<Map<String, dynamic>> rows) async {
    var written = 0;
    for (final row in rows) {
      final id = _int(row, 'id');
      if (id == null) continue;
      await db.into(db.routineInstances).insert(
            RoutineInstancesCompanion.insert(
              id: Value(id),
              routineId: _int(row, 'routine_id') ?? 0,
              date: _int(row, 'date') ?? 0,
              completed: Value(_bool(row, 'completed')),
              notes: Value(_str(row, 'notes')),
            ),
            mode: InsertMode.insertOrReplace,
          );
      written++;
    }
    return written;
  }

  // ---- Row writers (insert-or-replace so an upsert is idempotent) ----

  Future<void> _writeTask(Map<String, dynamic> row, int updatedAt) =>
      db.into(db.tasks).insert(
            TasksCompanion.insert(
              id: Value(_int(row, 'id')!),
              title: _str(row, 'title') ?? 'Task',
              description: Value(_str(row, 'description')),
              dueAt: Value(_int(row, 'due_at')),
              priority: Value(_int(row, 'priority') ?? 1),
              completed: Value(_bool(row, 'completed')),
              category: Value(_str(row, 'category')),
              createdAt: _int(row, 'created_at') ?? 0,
              updatedAt: updatedAt,
            ),
            mode: InsertMode.insertOrReplace,
          );

  Future<void> _writeRoutine(Map<String, dynamic> row, int updatedAt) =>
      db.into(db.routines).insert(
            RoutinesCompanion.insert(
              id: Value(_int(row, 'id')!),
              name: _str(row, 'name') ?? 'Routine',
              icon: Value(_str(row, 'icon') ?? 'star'),
              scheduleType: Value(_str(row, 'schedule_type') ?? 'daily'),
              daysOfWeek: Value(_str(row, 'days_of_week') ?? ''),
              timeOfDay: Value(_int(row, 'time_of_day') ?? (8 * 60)),
              note: Value(_str(row, 'note')),
              enabled: Value(_bool(row, 'enabled')),
              createdAt: _int(row, 'created_at') ?? 0,
              updatedAt: Value(updatedAt),
            ),
            mode: InsertMode.insertOrReplace,
          );

  Future<void> _writeEvent(Map<String, dynamic> row, int updatedAt) =>
      db.into(db.calendarEvents).insert(
            CalendarEventsCompanion.insert(
              id: Value(_int(row, 'id')!),
              title: _str(row, 'title') ?? 'Event',
              location: Value(_str(row, 'location')),
              startAt: _int(row, 'start_at') ?? 0,
              endAt: _int(row, 'end_at') ?? 0,
              allDay: Value(_bool(row, 'all_day')),
              color: Value(_int(row, 'color') ?? 0xFF22D3EE),
              createdAt: _int(row, 'created_at') ?? 0,
              updatedAt: Value(updatedAt),
            ),
            mode: InsertMode.insertOrReplace,
          );

  Future<void> _writeReminder(Map<String, dynamic> row, int updatedAt) =>
      db.into(db.reminders).insert(
            RemindersCompanion.insert(
              id: Value(_int(row, 'id')!),
              title: _str(row, 'title') ?? 'Reminder',
              fireAt: _int(row, 'fire_at') ?? 0,
              taskId: Value(_int(row, 'task_id')),
              channel: Value(_str(row, 'channel') ?? 'reminders'),
              fired: Value(_bool(row, 'fired')),
              createdAt: _int(row, 'created_at') ?? 0,
              updatedAt: Value(updatedAt),
            ),
            mode: InsertMode.insertOrReplace,
          );

  // ---- Row value helpers (Supabase may return bools or 0/1 ints) ----

  static int? _int(Map<String, dynamic> row, String key) {
    final v = row[key];
    if (v is int) return v;
    if (v is double) return v.round();
    return int.tryParse(v?.toString() ?? '');
  }

  static bool _bool(Map<String, dynamic> row, String key) {
    final v = row[key];
    if (v is bool) return v;
    return (v as int? ?? 0) != 0;
  }

  static String? _str(Map<String, dynamic> row, String key) {
    final v = row[key];
    return v?.toString();
  }

  /// Full push + pull cycle, as triggered from Settings.
  Future<void> syncNow() async {
    await pushAll();
    await pullAll();
  }
}
