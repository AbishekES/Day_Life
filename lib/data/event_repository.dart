import 'package:drift/drift.dart' show Value;

import '../database/app_database.dart';

/// Domain operations for calendar events, on top of [AppDatabase].
class EventRepository {
  EventRepository(this.db);

  final AppDatabase db;

  Future<CalendarEvent> get(int id) async =>
      (await (db.select(db.calendarEvents)..where((t) => t.id.equals(id))).get())
          .first;

  Future<List<CalendarEvent>> forRange(int startMs, int endMs) =>
      db.getEventsBetween(startMs, endMs);

  Stream<List<CalendarEvent>> watchRange(int startMs, int endMs) =>
      db.watchEventsBetween(startMs, endMs);

  /// Events on a single local day.
  Future<List<CalendarEvent>> forDay(DateTime day) async {
    final start = DateTime(day.year, day.month, day.day);
    final end = start.add(const Duration(days: 1));
    return db.getEventsBetween(
      start.millisecondsSinceEpoch,
      end.millisecondsSinceEpoch - 1,
    );
  }

  Future<List<CalendarEvent>> getAll() => db.getEvents();

  Future<int> create({
    required String title,
    String? location,
    required DateTime startAt,
    required DateTime endAt,
    bool allDay = false,
    int color = 0xFF22D3EE,
  }) {
    final now = DateTime.now().millisecondsSinceEpoch;
    return db.insertEvent(CalendarEventsCompanion.insert(
      title: title,
      location: Value(location),
      startAt: startAt.millisecondsSinceEpoch,
      endAt: endAt.millisecondsSinceEpoch,
      allDay: Value(allDay),
      color: Value(color),
      createdAt: now,
      updatedAt: Value(now),
    ));
  }

  Future<void> update({
    required int id,
    String? title,
    String? location,
    DateTime? startAt,
    DateTime? endAt,
    bool? allDay,
    int? color,
  }) async {
    final row = await get(id);
    await db.updateEvent(CalendarEventsCompanion(
      id: Value(id),
      title: Value(title ?? row.title),
      location: Value(location ?? row.location),
      startAt: Value(startAt?.millisecondsSinceEpoch ?? row.startAt),
      endAt: Value(endAt?.millisecondsSinceEpoch ?? row.endAt),
      allDay: Value(allDay ?? row.allDay),
      color: Value(color ?? row.color),
      createdAt: Value(row.createdAt),
      updatedAt: Value(DateTime.now().millisecondsSinceEpoch),
    ));
  }

  Future<void> remove(int id) => db.deleteEvent(id);
}
