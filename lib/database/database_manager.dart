import 'dart:io';

import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart' show NativeDatabase;
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import 'app_database.dart';

/// Owns the app's [AppDatabase] instances (offline-first data isolation: one
/// SQLite file per user).
///
/// * Guest data lives in `daylife_guest.db`.
/// * A signed-in user's data lives in `daylife_<uid>.db`.
///
/// The first time a real user's (empty) database is switched to, the demo
/// data the user was working with in guest mode is carried over, so edits
/// made while browsing are not lost.
class DatabaseManager {
  DatabaseManager();

  static const String guestId = 'guest';

  AppDatabase? _db;
  String _dbId = '';

  /// The database the app currently uses. Null until [open] has been called.
  AppDatabase? get current => _db;

  /// The id the current database was opened for (empty before [open]).
  String get currentId => _dbId;

  /// Opens the database for [userId]. When switching users the previous
  /// database is closed first.
  ///
  /// [seedDemoDataIfEmpty] seeds the guest database with demo content on
  /// first launch.
  Future<AppDatabase> open(String userId) async {
    if (_db != null && _dbId == userId) return _db!;

    // Carry guest data into a brand-new user database before closing the
    // old one (the copy needs both databases open).
    if (userId != guestId && _db != null && _dbId == guestId) {
      final dst = await DatabaseManager._openFile(userId);
      if ((await dst.getTasks()).isEmpty) {
        await _copyAll(_db!, dst);
      }
      await _db!.close();
      _db = dst;
    } else {
      await _db?.close();
      _db = await DatabaseManager._openFile(userId);
    }
    _dbId = userId;

    if (userId == guestId) {
      await seedDemoDataIfEmpty(_db!);
    }
    return _db!;
  }

  /// Closes and drops the current database.
  Future<void> close() async {
    await _db?.close();
    _db = null;
    _dbId = '';
  }

  static Future<AppDatabase> _openFile(String userId) async {
    final dir = await getApplicationDocumentsDirectory();
    final file = File(
      p.join(dir.path, 'daylife_${userId == guestId ? 'guest' : userId}.db'),
    );
    final db = AppDatabase(NativeDatabase(file));
    // Open the connection so the schema is created eagerly.
    await db.doWhenOpened((_) => true);
    return db;
  }

  /// In-memory database for unit / widget tests.
  static AppDatabase openInMemory() => AppDatabase(NativeDatabase.memory());

  /// Seeds [db] with demo data when it contains none.
  static Future<void> seedDemoDataIfEmpty(AppDatabase db) async {
    if ((await db.getTasks()).isNotEmpty) return;

    final now = DateTime.now();
    final nowMs = now.millisecondsSinceEpoch;
    final todayStart = DateTime(now.year, now.month, now.day);

    int at(DateTime base, int hours) =>
        base.add(Duration(hours: hours)).millisecondsSinceEpoch;

    await db.insertTask(TasksCompanion.insert(
      title: 'Review weekly goals',
      description: const Value('Check progress on top-3 priorities.'),
      dueAt: Value(at(todayStart, 10)),
      priority: const Value(2),
      completed: const Value(false),
      category: const Value('work'),
      createdAt: nowMs,
      updatedAt: nowMs,
    ));
    await db.insertTask(TasksCompanion.insert(
      title: 'Grocery run',
      description: const Value('Milk, eggs, oats, coffee beans.'),
      dueAt: Value(at(todayStart, 18)),
      priority: const Value(1),
      completed: const Value(false),
      category: const Value('home'),
      createdAt: nowMs,
      updatedAt: nowMs,
    ));
    await db.insertTask(TasksCompanion.insert(
      title: 'Ship project draft',
      description: const Value('Send the v0.1 draft to the team.'),
      dueAt: Value(at(todayStart, 16)),
      priority: const Value(3),
      completed: const Value(false),
      category: const Value('work'),
      createdAt: nowMs,
      updatedAt: nowMs,
    ));

    final today = DateUtilsCompact.today();
    final tomorrow = DateUtilsCompact.today(1);
    final yesterday = DateUtilsCompact.today(-1);

    final morning = await db.insertRoutine(RoutinesCompanion.insert(
      name: 'Morning routine',
      icon: const Value('sunrise'),
      scheduleType: const Value('daily'),
      daysOfWeek: const Value(''),
      timeOfDay: const Value(7 * 60),
      note: const Value('Stretch, hydrate, plan the day.'),
      enabled: const Value(true),
      createdAt: nowMs,
    ));
    final gym = await db.insertRoutine(RoutinesCompanion.insert(
      name: 'Gym session',
      icon: const Value('fitness'),
      scheduleType: const Value('daily'),
      daysOfWeek: const Value(''),
      timeOfDay: const Value(18 * 60 + 30),
      note: const Value('Upper body, 45 min.'),
      enabled: const Value(true),
      createdAt: nowMs,
    ));
    await db.insertRoutine(RoutinesCompanion.insert(
      name: 'Read 20 pages',
      icon: const Value('book'),
      scheduleType: const Value('weekly'),
      daysOfWeek: const Value('1,3,5'),
      timeOfDay: const Value(21 * 60),
      note: const Value(''),
      enabled: const Value(true),
      createdAt: nowMs,
    ));

    await db.insertRoutineInstance(RoutineInstancesCompanion.insert(
      routineId: morning,
      date: yesterday,
      completed: const Value(true),
      notes: const Value('Did it early, felt great.'),
    ));
    await db.insertRoutineInstance(RoutineInstancesCompanion.insert(
      routineId: morning,
      date: today,
      completed: const Value(true),
      notes: const Value(''),
    ));
    await db.insertRoutineInstance(RoutineInstancesCompanion.insert(
      routineId: gym,
      date: today,
      completed: const Value(false),
      notes: const Value(''),
    ));
    await db.insertRoutineInstance(RoutineInstancesCompanion.insert(
      routineId: gym,
      date: tomorrow,
      completed: const Value(false),
      notes: const Value(''),
    ));

    await db.insertEvent(CalendarEventsCompanion.insert(
      title: 'Team standup',
      location: const Value('Zoom'),
      startAt: at(todayStart, 9),
      endAt: at(todayStart, 9) + 30 * 60000,
      allDay: const Value(false),
      color: const Value(0xFF22D3EE),
      createdAt: nowMs,
    ));
    await db.insertEvent(CalendarEventsCompanion.insert(
      title: 'Lunch with Sam',
      location: const Value('Café Luna'),
      startAt: at(todayStart, 13),
      endAt: at(todayStart, 13) + 60 * 60000,
      allDay: const Value(false),
      color: const Value(0xFFAB8FFE),
      createdAt: nowMs,
    ));
    await db.insertEvent(CalendarEventsCompanion.insert(
      title: 'Dentist appointment',
      startAt: at(todayStart.add(const Duration(days: 2)), 0),
      endAt: at(todayStart.add(const Duration(days: 2)), 0) + 30 * 60000,
      allDay: const Value(false),
      color: const Value(0xFFFFB147),
      createdAt: nowMs,
    ));

    await db.insertReminder(RemindersCompanion.insert(
      title: 'Water the plants',
      fireAt: at(todayStart, 19),
      channel: const Value('reminders'),
      fired: const Value(false),
      createdAt: nowMs,
    ));
    await db.insertReminder(RemindersCompanion.insert(
      title: 'Evening alarm',
      fireAt: at(todayStart.add(const Duration(days: 1)), 7),
      channel: const Value('alarms'),
      fired: const Value(false),
      createdAt: nowMs,
    ));
  }

  /// Copies every row from [src] into [dst] (both must be open).
  static Future<void> _copyAll(AppDatabase src, AppDatabase dst) async {
    for (final t in await src.getTasks()) {
      await dst.insertTask(TasksCompanion.insert(
        id: Value(t.id),
        title: t.title,
        description: Value(t.description),
        dueAt: Value(t.dueAt),
        priority: Value(t.priority),
        completed: Value(t.completed),
        category: Value(t.category),
        createdAt: t.createdAt,
        updatedAt: t.updatedAt,
      ));
    }

    final newRoutineIds = <int, int>{};
    for (final r in await src.getRoutines()) {
      newRoutineIds[r.id] = await dst.insertRoutine(RoutinesCompanion.insert(
        id: Value(r.id),
        name: r.name,
        icon: Value(r.icon),
        scheduleType: Value(r.scheduleType),
        daysOfWeek: Value(r.daysOfWeek),
        timeOfDay: Value(r.timeOfDay),
        note: Value(r.note),
        enabled: Value(r.enabled),
        createdAt: r.createdAt,
      ));
    }

    for (final i in await src.select(src.routineInstances).get()) {
      await dst.insertRoutineInstance(RoutineInstancesCompanion.insert(
        id: Value(i.id),
        routineId: newRoutineIds[i.routineId] ?? i.routineId,
        date: i.date,
        completed: Value(i.completed),
        notes: Value(i.notes),
      ));
    }

    final nowMs = DateTime.now().millisecondsSinceEpoch;
    for (final e in await src.getEventsBetween(
        0, nowMs + 10 * 365 * 86400000)) {
      await dst.insertEvent(CalendarEventsCompanion.insert(
        id: Value(e.id),
        title: e.title,
        location: Value(e.location),
        startAt: e.startAt,
        endAt: e.endAt,
        allDay: Value(e.allDay),
        color: Value(e.color),
        createdAt: e.createdAt,
      ));
    }

    for (final m in await src.getReminders()) {
      await dst.insertReminder(RemindersCompanion.insert(
        id: Value(m.id),
        title: m.title,
        fireAt: m.fireAt,
        taskId: Value(m.taskId),
        channel: Value(m.channel),
        fired: Value(m.fired),
        createdAt: m.createdAt,
      ));
    }
  }
}

/// Compact-date helper kept local so the database layer has no dependency on
/// `lib/utils` (which imports `intl`/`flutter`).
class DateUtilsCompact {
  DateUtilsCompact._();

  static int today([int offsetDays = 0]) {
    final n = DateTime.now().add(Duration(days: offsetDays));
    return n.year * 10000 + n.month * 100 + n.day;
  }
}
