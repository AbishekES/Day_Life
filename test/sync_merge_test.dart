import 'package:daylife/database/app_database.dart';
import 'package:daylife/services/sync_service.dart';
import 'package:daylife/state/auth_provider.dart';
import 'package:daylife/state/data_scope.dart';
import 'package:drift/drift.dart' show Value;
import 'package:flutter_test/flutter_test.dart';

/// Tests the two-way sync merge logic without Supabase:
/// [SyncService.applyRemoteRows] merges cloud-shaped rows (snake_case)
/// into the local in-memory database with last-write-wins on
/// `updated_at`.
void main() {
  late DataScope scope;
  late SyncService sync;

  setUp(() {
    scope = DataScope.test(AuthProvider());
    sync = scope.sync;
  });

  tearDown(() async {
    await scope.db.close();
  });

  group('offline build behavior', () {
    test('push/pull/sync are no-ops when Supabase is not configured',
        () async {
      expect(sync.enabled, isFalse);
      await sync.pushAll();
      await sync.pullAll();
      await sync.syncNow();
      expect(sync.isBusy, isFalse);
      expect(sync.lastResult, isNull); // untouched — nothing ran
      expect(sync.lastSync, isNull);
    });
  });

  group('tasks merge (last-write-wins)', () {
    test('remote row newer than local overwrites the local copy', () async {
      final db = scope.db;
      await db.insertTask(TasksCompanion.insert(
        id: const Value(1),
        title: 'local',
        createdAt: 1000,
        updatedAt: 2000,
      ));

      final written = await sync.applyRemoteRows('tasks', [
        {
          'id': 1,
          'title': 'remote edit',
          'updated_at': 3000, // newer than local
        },
      ]);

      expect(written, 1);
      expect((await db.getTask(1)).title, 'remote edit');
      expect((await db.getTask(1)).updatedAt, 3000);
    });

    test('remote row older or equal to local is skipped', () async {
      final db = scope.db;
      await db.insertTask(TasksCompanion.insert(
        id: const Value(1),
        title: 'local',
        createdAt: 1000,
        updatedAt: 5000,
      ));
      await db.insertTask(TasksCompanion.insert(
        id: const Value(2),
        title: 'local2',
        createdAt: 1000,
        updatedAt: 5000,
      ));

      final written = await sync.applyRemoteRows('tasks', [
        {'id': 1, 'title': 'old', 'updated_at': 4999},
        {'id': 2, 'title': 'same-ts', 'updated_at': 5000}, // not strictly newer → skipped
      ]);

      expect(written, 0);
      expect((await db.getTask(1)).title, 'local');
      expect(await db.getTasks(), hasLength(2));
    });

    test('row unknown locally is created', () async {
      final written = await sync.applyRemoteRows('tasks', [
        {
          'id': 42,
          'title': 'brand new',
          'description': 'from cloud',
          'created_at': 1,
          'updated_at': 2,
        },
      ]);

      expect(written, 1);
      final row = await scope.db.getTask(42);
      expect(row.title, 'brand new');
      expect(row.description, 'from cloud');
      expect(row.updatedAt, 2);
    });

    test('missing optional fields fall back to safe defaults', () async {
      final written =
          await sync.applyRemoteRows('tasks', [
        {'id': 7}, // bare row
      ]);
      expect(written, 1);
      final row = await scope.db.getTask(7);
      expect(row.title, 'Task');
      expect(row.priority, 1);
      expect(row.completed, isFalse);
    });
  });

  group('other tables', () {
    test('routine merge honors updated_at', () async {
      final db = scope.db;
      await db.insertRoutine(RoutinesCompanion.insert(
        id: const Value(1),
        name: 'local',
        createdAt: 1000,
      ));

      final written = await sync.applyRemoteRows('routines', [
        {'id': 1, 'name': 'cloud', 'updated_at': 9000},
      ]);
      expect(written, 1);
      expect((await db.getRoutine(1)).name, 'cloud');
    });

    test('event merge honors updated_at', () async {
      final db = scope.db;
      await db.insertEvent(CalendarEventsCompanion.insert(
        id: const Value(1),
        title: 'local',
        startAt: 1,
        endAt: 2,
        createdAt: 1000,
      ));

      final written = await sync.applyRemoteRows('events', [
        {'id': 1, 'title': 'cloud', 'start_at': 5, 'end_at': 9, 'updated_at': 2000},
      ]);
      expect(written, 1);
      expect((await db.getEventsBetween(0, 99)).map((e) => e.title), ['cloud']);
    });

    test('reminder merge honors updated_at', () async {
      final db = scope.db;
      await db.insertReminder(RemindersCompanion.insert(
        id: const Value(1),
        title: 'local',
        fireAt: 100,
        createdAt: 1000,
      ));

      final written = await sync.applyRemoteRows('reminders', [
        {'id': 1, 'title': 'cloud', 'fire_at': 200, 'updated_at': 4000},
      ]);
      expect(written, 1);
      expect((await db.getReminders()).single.title, 'cloud');
    });

    test('instance rows are always upserted (no timestamps)', () async {
      final db = scope.db;
      await db.insertRoutine(RoutinesCompanion.insert(
        id: const Value(1),
        name: 'r',
        createdAt: 1000,
      ));

      final written = await sync.applyRemoteRows('routine_instances', [
        {
          'id': 5,
          'routine_id': 1,
          'date': 20261225,
          'completed': 1, // Supabase may send 0/1 ints
          'notes': 'done',
        },
      ]);
      expect(written, 1);

      final row = await (db.select(db.routineInstances)
            ..where((t) => t.id.equals(5)))
          .get();
      expect(row.single.completed, isTrue);
      expect(row.single.notes, 'done');

      // Upsert again — no duplicates.
      final written2 = await sync.applyRemoteRows('routine_instances', [
        {'id': 5, 'routine_id': 1, 'date': 20261225, 'completed': 0},
      ]);
      expect(written2, 1);
      expect(
          await (db.select(db.routineInstances)
                  ..where((t) => t.id.equals(5)))
              .get(),
          hasLength(1));
    });

    test('unknown table throws ArgumentError', () async {
      expect(() => sync.applyRemoteRows('nope', const []), throwsArgumentError);
    });
  });

  test('rows without an id are ignored', () async {
    final written = await sync.applyRemoteRows('tasks', [
      {'title': 'no id'},
    ]);
    expect(written, 0);
  });
}
