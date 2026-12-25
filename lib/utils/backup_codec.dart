import 'dart:convert';

import 'package:drift/drift.dart' show InsertMode, Value;

import '../database/app_database.dart';

/// JSON backup / restore codec with an FNV-1a integrity checksum.
///
/// The snapshot is self-describing (`v: 1`), validated on restore, and
/// applied with insert-or-replace so a restore is idempotent.
class BackupCodec {
  BackupCodec._();

  static const int version = 1;

  /// Builds the snapshot string.
  static String encode(AppDatabase db,
      {required List<Task> tasks,
      required List<Routine> routines,
      required List<RoutineInstance> instances,
      required List<CalendarEvent> events,
      required List<Reminder> reminders}) {
    final payload = jsonEncode({
      'tasks': tasks.map(_taskJson).toList(),
      'routines': routines.map(_routineJson).toList(),
      'instances': instances.map(_instanceJson).toList(),
      'events': events.map(_eventJson).toList(),
      'reminders': reminders.map(_reminderJson).toList(),
    });
    return jsonEncode({
      'v': version,
      'checksum': fnv1a(payload),
      'data': jsonDecode(payload),
      'exportedAt': DateTime.now().toIso8601String(),
    });
  }

  /// Validates + applies a snapshot into [db]. Throws [FormatException] when
  /// the checksum does not match or the structure is wrong.
  static Future<void> decode(AppDatabase db, String snapshot) async {
    final root = jsonDecode(snapshot) as Map<String, dynamic>;
    if (root['v'] != version) {
      throw FormatException('Unsupported backup version: ${root['v']}');
    }
    final payload = jsonEncode(root['data']);
    if (fnv1a(payload) != root['checksum']) {
      throw FormatException('Backup checksum mismatch — file is corrupted.');
    }
    final data = root['data'] as Map<String, dynamic>;

    await db.transaction(() async {
      for (final e in (data['events'] as List<dynamic>? ?? const [])
          .cast<Map<String, dynamic>>()) {
        await db.into(db.calendarEvents).insert(
              CalendarEventsCompanion.insert(
                id: Value(e['id'] as int),
                title: e['title'] as String,
                location: Value(e['location'] as String?),
                startAt: e['startAt'] as int,
                endAt: e['endAt'] as int,
                allDay: Value((e['allDay'] as int?) == 1 ||
                    e['allDay'] == true),
                color: Value(e['color'] as int? ?? 0xFF22D3EE),
                createdAt: e['createdAt'] as int? ??
                    DateTime.now().millisecondsSinceEpoch,
                updatedAt: Value(e['updatedAt'] as int? ?? 0),
              ),
              mode: InsertMode.insertOrReplace,
            );
      }
      for (final r in (data['routines'] as List<dynamic>? ?? const [])
          .cast<Map<String, dynamic>>()) {
        await db.into(db.routines).insert(
              RoutinesCompanion.insert(
                id: Value(r['id'] as int),
                name: r['name'] as String,
                icon: Value(r['icon'] as String? ?? 'star'),
                scheduleType: Value(r['scheduleType'] as String? ?? 'daily'),
                daysOfWeek: Value(r['daysOfWeek'] as String? ?? ''),
                timeOfDay: Value(r['timeOfDay'] as int? ?? 480),
                note: Value(r['note'] as String?),
                enabled: Value((r['enabled'] as int?) == 1 ||
                    r['enabled'] == true),
                createdAt: r['createdAt'] as int? ??
                    DateTime.now().millisecondsSinceEpoch,
                updatedAt: Value(r['updatedAt'] as int? ?? 0),
              ),
              mode: InsertMode.insertOrReplace,
            );
      }
      for (final t in (data['tasks'] as List<dynamic>? ?? const [])
          .cast<Map<String, dynamic>>()) {
        await db.into(db.tasks).insert(
              TasksCompanion.insert(
                id: Value(t['id'] as int),
                title: t['title'] as String,
                description: Value(t['description'] as String?),
                dueAt: Value(t['dueAt'] as int?),
                priority: Value(t['priority'] as int? ?? 1),
                completed: Value((t['completed'] as int?) == 1 ||
                    t['completed'] == true),
                category: Value(t['category'] as String?),
                createdAt: t['createdAt'] as int? ??
                    DateTime.now().millisecondsSinceEpoch,
                updatedAt: t['updatedAt'] as int? ??
                    DateTime.now().millisecondsSinceEpoch,
              ),
              mode: InsertMode.insertOrReplace,
            );
      }
      for (final i in (data['instances'] as List<dynamic>? ?? const [])
          .cast<Map<String, dynamic>>()) {
        await db.into(db.routineInstances).insert(
              RoutineInstancesCompanion.insert(
                id: Value(i['id'] as int),
                routineId: i['routineId'] as int,
                date: i['date'] as int,
                completed: Value((i['completed'] as int?) == 1 ||
                    i['completed'] == true),
                notes: Value(i['notes'] as String?),
              ),
              mode: InsertMode.insertOrReplace,
            );
      }
      for (final m in (data['reminders'] as List<dynamic>? ?? const [])
          .cast<Map<String, dynamic>>()) {
        await db.into(db.reminders).insert(
              RemindersCompanion.insert(
                id: Value(m['id'] as int),
                title: m['title'] as String,
                fireAt: m['fireAt'] as int,
                taskId: Value(m['taskId'] as int?),
                channel: Value(m['channel'] as String? ?? 'reminders'),
                fired: Value((m['fired'] as int?) == 1 || m['fired'] == true),
                createdAt: m['createdAt'] as int? ??
                    DateTime.now().millisecondsSinceEpoch,
                updatedAt: Value(m['updatedAt'] as int? ?? 0),
              ),
              mode: InsertMode.insertOrReplace,
            );
      }
    });
  }

  // ---- JSON shapes (snake_case, booleans as 0/1 for SQL compatibility) ----

  static Map<String, dynamic> _taskJson(Task t) => {
        'id': t.id,
        'title': t.title,
        'description': t.description,
        'dueAt': t.dueAt,
        'priority': t.priority,
        'completed': t.completed ? 1 : 0,
        'category': t.category,
        'createdAt': t.createdAt,
        'updatedAt': t.updatedAt,
      };

  static Map<String, dynamic> _routineJson(Routine r) => {
        'id': r.id,
        'name': r.name,
        'icon': r.icon,
        'scheduleType': r.scheduleType,
        'daysOfWeek': r.daysOfWeek,
        'timeOfDay': r.timeOfDay,
        'note': r.note,
        'enabled': r.enabled ? 1 : 0,
        'createdAt': r.createdAt,
        'updatedAt': r.updatedAt,
      };

  static Map<String, dynamic> _instanceJson(RoutineInstance i) => {
        'id': i.id,
        'routineId': i.routineId,
        'date': i.date,
        'completed': i.completed ? 1 : 0,
        'notes': i.notes,
      };

  static Map<String, dynamic> _eventJson(CalendarEvent e) => {
        'id': e.id,
        'title': e.title,
        'location': e.location,
        'startAt': e.startAt,
        'endAt': e.endAt,
        'allDay': e.allDay ? 1 : 0,
        'color': e.color,
        'createdAt': e.createdAt,
        'updatedAt': e.updatedAt,
      };

  static Map<String, dynamic> _reminderJson(Reminder m) => {
        'id': m.id,
        'title': m.title,
        'fireAt': m.fireAt,
        'taskId': m.taskId,
        'channel': m.channel,
        'fired': m.fired ? 1 : 0,
        'createdAt': m.createdAt,
        'updatedAt': m.updatedAt,
      };

  /// 32-bit FNV-1a checksum (hex, 8 chars).
  static String fnv1a(String data) {
    var h = 0x811C9DC5;
    for (final code in data.codeUnits) {
      h = (h ^ code) * 0x01000193 & 0xFFFFFFFF;
    }
    return h.toRadixString(16).padLeft(8, '0');
  }
}
