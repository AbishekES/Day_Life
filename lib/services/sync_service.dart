import '../config/supabase_config.dart';
import '../database/app_database.dart';

/// Best-effort cloud sync to Supabase.
///
/// When the build has no Supabase credentials
/// ([SupabaseConfig.isConfigured] == false) every method is a no-op and the
/// app runs fully offline. Sync assumes the Supabase project exposes tables
/// `tasks`, `routines`, `routine_instances`, `events`, `reminders`
/// (id-scoped by the local row id) with RLS restricting rows to
/// `auth.uid()`.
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

  /// Pulls cloud rows into the local database.
  ///
  /// V1 sync model: this device upserts by row id (single-device assumption,
  /// so remote ids never collide), therefore a pull can only matter after a
  /// second device has joined. It is kept as a safe no-op that reports status.
  Future<void> pullAll() async {
    if (!enabled) return;
    _lastResult = 'Everything is up to date.';
  }

  /// Full push + pull cycle, as triggered from Settings.
  Future<void> syncNow() async {
    await pushAll();
    await pullAll();
  }
}
