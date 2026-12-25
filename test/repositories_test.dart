import 'package:daylife/data/settings_repository.dart';
import 'package:daylife/database/app_database.dart';
import 'package:daylife/state/auth_provider.dart';
import 'package:daylife/state/data_scope.dart';
import 'package:daylife/utils/date_utils.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:drift/drift.dart' show Value;

void main() {
  late DataScope scope;

  setUp(() {
    scope = DataScope.test(AuthProvider());
  });

  tearDown(() async {
    await scope.db.close();
  });

  group('TaskRepository', () {
    test('create, get, update, toggle, remove', () async {
      final tasks = scope.tasks;
      final due = DateTime(2026, 12, 25, 9, 30);

      final id = await tasks.create(
        title: 'Buy groceries',
        description: 'Milk, eggs',
        dueAt: due,
        priority: 2,
        category: 'errands',
      );
      expect(id, greaterThan(0));

      var row = await tasks.get(id);
      expect(row.title, 'Buy groceries');
      expect(row.priority, 2);
      expect(row.dueAt, due.millisecondsSinceEpoch);

      await tasks.update(id: id, title: 'Buy more groceries');
      row = await tasks.get(id);
      expect(row.title, 'Buy more groceries');

      expect(await tasks.toggleCompleted(id), isTrue);
      expect(await tasks.toggleCompleted(id), isFalse);

      // getAll filters
      expect(await tasks.getAll(completed: false), hasLength(1));
      await tasks.setCompleted(id, true);
      expect(await tasks.getAll(completed: true), hasLength(1));

      await tasks.remove(id);
      expect(await tasks.getAll(), isEmpty);
    });

    test('removing a task cascade-deletes its reminders', () async {
      final tasks = scope.tasks;
      final id = await tasks.create(title: 'with reminder');
      await scope.db.insertReminder(
        RemindersCompanion.insert(
          title: 'rem',
          fireAt: 1,
          taskId: Value(id),
          createdAt: 1,
        ),
      );
      expect(await scope.db.getReminders(), hasLength(1));

      await tasks.remove(id);
      expect(await scope.db.getReminders(), isEmpty);
    });
  });

  group('RoutineRepository', () {
    test('create, ensureToday, toggle instance, remove', () async {
      final routines = scope.routines;
      final id = await routines.create(
        name: 'Morning run',
        scheduleType: 'daily',
      );
      expect(id, greaterThan(0));

      // Daily routine gets an instance for today.
      await routines.ensureToday();
      final instances = await routines.forDate(DateUtils.compactToday());
      expect(instances, hasLength(1));
      expect(instances.first.instance.completed, isFalse);

      final next = await routines.toggleInstance(instances.first.instance.id);
      expect(next, isTrue);

      // Removing the routine cascade-deletes its instances.
      await routines.remove(id);
      expect(await scope.db.getAllRoutineInstances(), isEmpty);
    });

    test('weekly routine only gets an instance on matching weekdays',
        () async {
      final routines = scope.routines;
      final todayWd = DateTime.now().weekday; // 1..7
      final otherWd = todayWd == 1 ? 7 : todayWd - 1;

      await routines.create(
        name: 'Match',
        scheduleType: 'weekly',
        days: [todayWd],
      );
      await routines.create(
        name: 'No-match',
        scheduleType: 'weekly',
        days: [otherWd],
      );
      await routines.ensureToday();
      final instances = await routines.forDate(DateUtils.compactToday());
      expect(instances.map((j) => j.routine.name), ['Match']);
    });

    test('update changes fields without breaking instances', () async {
      final routines = scope.routines;
      final id = await routines.create(name: 'Old', scheduleType: 'daily');
      await routines.ensureToday();
      await routines.update(id: id, name: 'Renamed', timeOfDay: 10 * 60);
      final row = await routines.get(id);
      expect(row.name, 'Renamed');
      expect(row.timeOfDay, 10 * 60);
      expect(await routines.forDate(DateUtils.compactToday()), hasLength(1));
    });
  });

  group('EventRepository', () {
    test('create, range query, update, remove', () async {
      final events = scope.events;
      final start = DateTime(2026, 12, 24, 10);
      final end = start.add(const Duration(hours: 2));

      final id = await events.create(
        title: 'Design review',
        location: 'Room 4',
        startAt: start,
        endAt: end,
        color: 0xFF45DFA4,
      );
      final day = await events.forDay(DateTime(2026, 12, 24));
      expect(day.map((e) => e.title), contains('Design review'));

      await events.update(id: id, title: 'Design review v2');
      expect((await events.get(id)).title, 'Design review v2');

      await events.remove(id);
      expect(await events.getAll(), isEmpty);
    });
  });

  group('ReminderRepository', () {
    test('upcoming / fired split, markFired, remove', () async {
      final reminders = scope.reminders;
      final future = DateTime.now().add(const Duration(days: 2));
      final past = DateTime.now().subtract(const Duration(days: 2));

      final idFuture =
          await reminders.create(title: 'later', fireAt: future);
      final idPast = await reminders.create(title: 'past', fireAt: past);

      final upcoming = await reminders.getUpcoming();
      expect(upcoming.map((r) => r.id), [idFuture]);
      expect(await reminders.getFired(), hasLength(1));

      await reminders.markFired(idFuture);
      expect((await reminders.get(idFuture)).fired, isTrue);
      expect(await reminders.getUpcoming(), isEmpty);

      await reminders.remove(idPast);
      expect(await reminders.getAll(), hasLength(1));
    });
  });

  group('SettingsRepository', () {
    test('set/get, bool and int accessors', () async {
      final settings = scope.settings;
      expect(await settings.get('missing'), isNull);

      await settings.set('key', 'value');
      expect(await settings.get('key'), 'value');

      await settings.setBool(SettingsRepository.keyOnboardingDone, true);
      expect(await settings.getBool(SettingsRepository.keyOnboardingDone),
          isTrue);
      expect(
          await settings.getBool(SettingsRepository.keySnoozeMinutes,
              fallback: true),
          isTrue); // unset key uses the fallback

      await settings.set(SettingsRepository.keySnoozeMinutes, '15');
      expect(await settings.getInt(SettingsRepository.keySnoozeMinutes), 15);

      final all = await settings.getAll();
      expect(all, containsPair(SettingsRepository.keyOnboardingDone, 'true'));
    });
  });

  test('clearAllData wipes user data but keeps settings', () async {
    await scope.tasks.create(title: 't');
    final routineId = await scope.routines.create(name: 'r');
    await scope.routines.ensureToday();
    await scope.db.insertEvent(
      CalendarEventsCompanion.insert(
        title: 'e',
        startAt: 1,
        endAt: 2,
        createdAt: 1,
      ),
    );
    await scope.settings.setBool(SettingsRepository.keyOnboardingDone, true);

    await scope.db.clearAllData();

    expect(await scope.tasks.getAll(), isEmpty);
    expect(await scope.routines.getAll(), isEmpty);
    expect(await scope.db.getAllRoutineInstances(), isEmpty);
    expect(await scope.events.getAll(), isEmpty);
    expect(await scope.db.getReminders(), isEmpty);
    expect(await scope.settings.getBool(SettingsRepository.keyOnboardingDone),
        isTrue);
    expect(routineId, greaterThan(0));
  });

  test('DataScope.test exposes an open in-memory database', () {
    expect(scope.isOpen, isTrue);
    expect(scope.currentId, isNotEmpty);
    expect(scope.isOpenFor('someone-else'), isFalse);
  });
}
