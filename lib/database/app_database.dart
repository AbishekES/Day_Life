import 'package:drift/drift.dart';

part 'app_database.g.dart';

/// A single task.
class Tasks extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get title => text().withLength(min: 1, max: 200)();
  TextColumn get description => text().nullable()();
  /// Epoch milliseconds (nullable = no due date).
  IntColumn get dueAt => integer().nullable()();
  /// 1 = low, 2 = medium, 3 = high.
  IntColumn get priority => integer().withDefault(const Constant(1))();
  BoolColumn get completed => boolean().withDefault(const Constant(false))();
  TextColumn get category => text().nullable()();
  IntColumn get createdAt => integer()();
  IntColumn get updatedAt => integer()();
}

/// A repeatable routine (habit).
class Routines extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text().withLength(min: 1, max: 120)();
  /// Icon key understood by [iconFor].
  TextColumn get icon => text().withDefault(const Constant('star'))();
  /// One of: daily, weekly, monthly.
  TextColumn get scheduleType => text().withDefault(const Constant('daily'))();
  /// Comma separated 1..7 (Mon..Sun) for weekly.
  TextColumn get daysOfWeek => text().withDefault(const Constant(''))();
  /// Minutes since midnight (0..1439).
  IntColumn get timeOfDay => integer().withDefault(const Constant(8 * 60))();
  TextColumn get note => text().nullable()();
  BoolColumn get enabled => boolean().withDefault(const Constant(true))();
  IntColumn get createdAt => integer()();
  IntColumn get updatedAt => integer().withDefault(const Constant(0))();
}

/// A concrete instance of a routine on a specific day.
class RoutineInstances extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get routineId => integer()();
  /// Compact date: yyyy * 10000 + mm * 100 + dd.
  IntColumn get date => integer()();
  BoolColumn get completed => boolean().withDefault(const Constant(false))();
  TextColumn get notes => text().nullable()();
}

/// A calendar event.
class CalendarEvents extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get title => text().withLength(min: 1, max: 200)();
  TextColumn get location => text().nullable()();
  IntColumn get startAt => integer()();
  IntColumn get endAt => integer()();
  BoolColumn get allDay => boolean().withDefault(const Constant(false))();
  /// ARGB color as int.
  IntColumn get color => integer().withDefault(const Constant(0xFF1E88E5))();
  IntColumn get createdAt => integer()();
  IntColumn get updatedAt => integer().withDefault(const Constant(0))();
}

/// A reminder / alarm.
class Reminders extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get title => text()();
  IntColumn get fireAt => integer()();
  IntColumn get taskId => integer().nullable()();
  TextColumn get channel => text().withDefault(const Constant('reminders'))();
  BoolColumn get fired => boolean().withDefault(const Constant(false))();
  IntColumn get createdAt => integer()();
  IntColumn get updatedAt => integer().withDefault(const Constant(0))();
}

/// Per-user key/value settings.
class SettingsTable extends Table {
  TextColumn get key => text().withLength(min: 1, max: 64)();
  TextColumn get value => text()();

  @override
  Set<Column> get primaryKey => {key};
}

@DriftDatabase(tables: [
  Tasks,
  Routines,
  RoutineInstances,
  CalendarEvents,
  Reminders,
  SettingsTable,
])
class AppDatabase extends _$AppDatabase {
  AppDatabase(super.executor);

  @override
  int get schemaVersion => 2;

  // v1 -> v2: add `updated_at` to routines, events and reminders so
  // two-way sync can merge with last-write-wins.
  @override
  MigrationStrategy get migration => MigrationStrategy(
        onUpgrade: (m, from, to) async {
          if (from < 2) {
            await m.addColumn(routines, routines.updatedAt);
            await m.addColumn(calendarEvents, calendarEvents.updatedAt);
            await m.addColumn(reminders, reminders.updatedAt);
          }
        },
      );

  // ---- Tasks ----

  Stream<List<Task>> watchTasks({bool? completed}) {
    final q = select(tasks);
    if (completed != null) {
      q.where((t) => t.completed.equals(completed));
    }
    q.orderBy([
      (t) => OrderingTerm(expression: t.dueAt, nulls: NullsOrder.last),
      (t) => OrderingTerm(expression: t.priority, mode: OrderingMode.desc),
      (t) => OrderingTerm(expression: t.createdAt),
    ]);
    return q.watch();
  }

  Future<List<Task>> getTasks({bool? completed}) async {
    final q = select(tasks);
    if (completed != null) {
      q.where((t) => t.completed.equals(completed));
    }
    q.orderBy([
      (t) => OrderingTerm(expression: t.dueAt, nulls: NullsOrder.last),
      (t) => OrderingTerm(expression: t.priority, mode: OrderingMode.desc),
    ]);
    return q.get();
  }

  Future<Task> getTask(int id) async =>
      (await (select(tasks)..where((t) => t.id.equals(id))).get()).first;

  Future<int> insertTask(TasksCompanion c) => into(tasks).insert(c);

  Future<bool> updateTask(TasksCompanion c) => update(tasks).replace(c);

  Future<int> deleteTask(int id) =>
      (delete(tasks)..where((t) => t.id.equals(id))).go();

  // ---- Routines ----

  Stream<List<Routine>> watchRoutines() {
    final q = select(routines);
    q.orderBy([(t) => OrderingTerm(expression: t.name)]);
    return q.watch();
  }

  Future<List<Routine>> getRoutines() async {
    final q = select(routines);
    q.orderBy([(t) => OrderingTerm(expression: t.name)]);
    return q.get();
  }

  Future<Routine> getRoutine(int id) async =>
      (await (select(routines)..where((t) => t.id.equals(id))).get()).first;

  Future<int> insertRoutine(RoutinesCompanion c) => into(routines).insert(c);

  Future<bool> updateRoutine(RoutinesCompanion c) => update(routines).replace(c);

  Future<int> deleteRoutine(int id) async {
    final rows = await deleteRoutineInstancesByRoutine(id);
    final r = await (delete(routines)..where((t) => t.id.equals(id))).go();
    return r + rows;
  }

  // ---- Routine instances ----

  Future<List<RoutineInstance>> getRoutineInstances(int routineId, int date) async =>
      (select(routineInstances)
            ..where((t) => t.routineId.equals(routineId) & t.date.equals(date)))
          .get();

  Future<int> insertRoutineInstance(RoutineInstancesCompanion c) =>
      into(routineInstances).insert(c);

  Future<bool> updateRoutineInstance(RoutineInstancesCompanion c) =>
      update(routineInstances).replace(c);

  Future<int> deleteRoutineInstancesByRoutine(int routineId) =>
      (delete(routineInstances)
            ..where((t) => t.routineId.equals(routineId)))
          .go();

  /// Instances for a given compact date, joined with the owning routine.
  Future<List<JoinedInstance>> instancesForDate(int date) async {
    final instances =
        await (select(routineInstances)..where((t) => t.date.equals(date))).get();
    if (instances.isEmpty) return const [];
    final routineIds = instances.map((e) => e.routineId).toSet().toList();
    final routineRows =
        await (select(routines)..where((t) => t.id.isIn(routineIds))).get();
    final byId = {for (final r in routineRows) r.id: r};
    return [
      for (final i in instances)
        if (byId[i.routineId] != null)
          JoinedInstance(i, byId[i.routineId]!),
    ];
  }

  /// Reactive instances for a given compact date, joined with routines.
  Stream<List<JoinedInstance>> watchInstancesForDate(int date) {
    return (select(routineInstances)..where((t) => t.date.equals(date)))
        .watch()
        .asyncMap((instances) async {
      if (instances.isEmpty) return <JoinedInstance>[];
      final ids = instances.map((i) => i.routineId).toSet().toList();
      final routineRows = await (select(routines)..where((t) => t.id.isIn(ids))).get();
      final byId = {for (final r in routineRows) r.id: r};
      return [
        for (final i in instances)
          if (byId[i.routineId] != null)
            JoinedInstance(i, byId[i.routineId]!),
      ];
    });
  }

  /// All instances between two compact dates (inclusive).
  Future<List<RoutineInstance>> instancesBetween(int fromCompact, int toCompact) =>
      (select(routineInstances)
            ..where((t) => t.date.isBiggerOrEqualValue(fromCompact) &
                t.date.isSmallerOrEqualValue(toCompact)))
          .get();

  /// Reactive variant of [instancesBetween] (for charts that must update
  /// when instances are toggled).
  Stream<List<RoutineInstance>> watchInstancesBetween(
          int fromCompact, int toCompact) =>
      (select(routineInstances)
            ..where((t) => t.date.isBiggerOrEqualValue(fromCompact) &
                t.date.isSmallerOrEqualValue(toCompact)))
          .watch();

  // ---- Events ----

  Stream<List<CalendarEvent>> watchEventsBetween(int startMs, int endMs) {
    final q = select(calendarEvents)
      ..where((t) =>
          t.endAt.isBiggerOrEqualValue(startMs) &
          t.startAt.isSmallerOrEqualValue(endMs));
    q.orderBy([(t) => OrderingTerm(expression: t.startAt)]);
    return q.watch();
  }

  Future<List<CalendarEvent>> getEventsBetween(int startMs, int endMs) async {
    final q = select(calendarEvents)
      ..where((t) =>
          t.endAt.isBiggerOrEqualValue(startMs) &
          t.startAt.isSmallerOrEqualValue(endMs));
    q.orderBy([(t) => OrderingTerm(expression: t.startAt)]);
    return q.get();
  }

  Future<List<CalendarEvent>> getEvents() =>
      (select(calendarEvents)..orderBy([(t) => OrderingTerm(expression: t.startAt)])).get();

  Future<List<RoutineInstance>> getAllRoutineInstances() =>
      (select(routineInstances)
            ..orderBy([(t) => OrderingTerm(expression: t.date)]))
          .get();

  Future<int> insertEvent(CalendarEventsCompanion c) => into(calendarEvents).insert(c);

  Future<bool> updateEvent(CalendarEventsCompanion c) =>
      update(calendarEvents).replace(c);

  Future<int> deleteEvent(int id) =>
      (delete(calendarEvents)..where((t) => t.id.equals(id))).go();

  // ---- Reminders ----

  Stream<List<Reminder>> watchReminders() {
    final q = select(reminders);
    q.orderBy([(t) => OrderingTerm(expression: t.fireAt)]);
    return q.watch();
  }

  Future<List<Reminder>> getReminders() async {
    final q = select(reminders);
    q.orderBy([(t) => OrderingTerm(expression: t.fireAt)]);
    return q.get();
  }

  Future<List<Reminder>> getUnfiredReminders() =>
      (select(reminders)..where((t) => t.fired.equals(false))).get();

  Future<int> insertReminder(RemindersCompanion c) => into(reminders).insert(c);

  Future<bool> updateReminder(RemindersCompanion c) => update(reminders).replace(c);

  Future<int> deleteReminder(int id) =>
      (delete(reminders)..where((t) => t.id.equals(id))).go();

  /// Deletes all user data (tasks, routines, instances, events, reminders)
  /// but keeps the key/value settings table.
  Future<void> clearAllData() async {
    await (delete(tasks)..where((t) => t.id.isNotNull())).go();
    await (delete(routineInstances)..where((t) => t.id.isNotNull())).go();
    await (delete(routines)..where((t) => t.id.isNotNull())).go();
    await (delete(calendarEvents)..where((t) => t.id.isNotNull())).go();
    await (delete(reminders)..where((t) => t.id.isNotNull())).go();
  }

  // ---- Settings (key/value) ----

  Future<String?> getSetting(String key) async {
    final row = await (select(settingsTable)..where((t) => t.key.equals(key)))
        .getSingleOrNull();
    return row?.value;
  }

  Future<bool> setSetting(String key, String value) async {
    final n = await into(settingsTable).insert(
      SettingsTableCompanion.insert(key: key, value: value),
      mode: InsertMode.insertOrReplace,
    );
    return n != 0;
  }

  Stream<Map<String, String>> watchSettings() {
    return select(settingsTable).watch().map((rows) => {for (final r in rows) r.key: r.value});
  }
}

/// A routine instance joined to its routine.
class JoinedInstance {
  final RoutineInstance instance;
  final Routine routine;

  const JoinedInstance(this.instance, this.routine);
}
