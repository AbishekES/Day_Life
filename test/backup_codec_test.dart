import 'dart:convert';

import 'package:daylife/state/auth_provider.dart';
import 'package:daylife/state/data_scope.dart';
import 'package:daylife/utils/backup_codec.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late DataScope source;

  setUp(() {
    source = DataScope.test(AuthProvider());
  });

  tearDown(() async {
    await source.db.close();
  });

  group('BackupCodec round-trip', () {
    test('encode + decode preserves every row', () async {
      final db = source.db;
      final taskId = await source.tasks.create(title: 't1', priority: 3);
      final routineId = await source.routines.create(name: 'r1');
      await source.routines.ensureToday();
      final eventId = await source.events.create(
        title: 'e1',
        startAt: DateTime(2026, 12, 25, 10),
        endAt: DateTime(2026, 12, 25, 11),
      );
      final instance =
          (await source.db.getAllRoutineInstances()).single;

      final snapshot = BackupCodec.encode(
        db,
        tasks: await db.getTasks(),
        routines: await db.getRoutines(),
        instances: await db.getAllRoutineInstances(),
        events: await db.getEvents(),
        reminders: await db.getReminders(),
      );
      expect(snapshot, contains('"v":1'));

      // Decode into a fresh database.
      final target = DataScope.test(AuthProvider());
      await BackupCodec.decode(target.db, snapshot);

      expect((await target.db.getTasks()).single.id, taskId);
      expect((await target.db.getRoutines()).single.id, routineId);
      expect((await target.db.getEvents()).single.id, eventId);
      final restoredInstance =
          (await target.db.getAllRoutineInstances()).single;
      expect(restoredInstance.id, instance.id);
      expect(restoredInstance.routineId, instance.routineId);

      // Idempotency: decoding the same snapshot again adds no duplicates.
      await BackupCodec.decode(target.db, snapshot);
      expect(await target.db.getTasks(), hasLength(1));
      expect(await target.db.getRoutines(), hasLength(1));
      expect(await target.db.getEvents(), hasLength(1));
      expect(await target.db.getAllRoutineInstances(), hasLength(1));

      await target.db.close();
    });

    test('decode is a no-op for an empty snapshot', () async {
      final db = source.db;
      final snapshot = BackupCodec.encode(
        db,
        tasks: const [],
        routines: const [],
        instances: const [],
        events: const [],
        reminders: const [],
      );
      final target = DataScope.test(AuthProvider());
      await BackupCodec.decode(target.db, snapshot);
      expect(await target.db.getTasks(), isEmpty);
      await target.db.close();
    });
  });

  group('integrity checks', () {
    test('tampered checksum is rejected', () async {
      final db = source.db;
      final snapshot = BackupCodec.encode(
        db,
        tasks: await db.getTasks(),
        routines: await db.getRoutines(),
        instances: await db.getAllRoutineInstances(),
        events: await db.getEvents(),
        reminders: await db.getReminders(),
      );
      final root = jsonDecode(snapshot) as Map<String, dynamic>;
      root['checksum'] = 'deadbeef';
      final target = DataScope.test(AuthProvider());
      expect(
          BackupCodec.decode(target.db, jsonEncode(root)),
          throwsA(isA<FormatException>()));
      await target.db.close();
    });

    test('unsupported version is rejected', () async {
      final db = source.db;
      final snapshot = BackupCodec.encode(
        db,
        tasks: const [],
        routines: const [],
        instances: const [],
        events: const [],
        reminders: const [],
      );
      final root = jsonDecode(snapshot) as Map<String, dynamic>;
      root['v'] = 999;
      final target = DataScope.test(AuthProvider());
      expect(
          BackupCodec.decode(target.db, jsonEncode(root)),
          throwsA(isA<FormatException>()));
      await target.db.close();
    });

    test('fnv1a matches the documented 32-bit test vectors', () {
      expect(BackupCodec.fnv1a(''), '811c9dc5'); // empty = offset basis
      expect(BackupCodec.fnv1a('a'), 'e40c292c');
    });
  });
}
