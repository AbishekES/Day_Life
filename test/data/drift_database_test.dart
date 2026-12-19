import 'dart:io';

import 'package:day_life/data/drift/database.dart';
import 'package:day_life/core/auth/auth_session_controller.dart';
import 'package:day_life/core/services/current_owner_provider.dart';
import 'package:day_life/presentation/providers/repository_providers.dart';
import 'package:day_life/presentation/providers/task_providers.dart';
import 'package:drift/drift.dart' show Value, Variable;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  late AppDatabase database;
  var databaseClosed = false;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    database = AppDatabase(NativeDatabase.memory());
    databaseClosed = false;
  });

  tearDown(() async {
    if (!databaseClosed) await database.close();
  });

  test('creates the local Drift schema', () async {
    final tables = await database
        .customSelect(
          "SELECT name FROM sqlite_master WHERE type = 'table' AND name = ?",
          variables: [Variable.withString('tasks')],
        )
        .get();

    expect(tables, hasLength(1));
    final version = await database
        .customSelect('PRAGMA user_version')
        .getSingle();
    expect(version.read<int>('user_version'), database.schemaVersion);
  });

  test('task reads and mutations are scoped to the requested owner', () async {
    await database.taskDao.insertTask(_task('task-a', ownerId: 'owner-a'));

    expect(await database.taskDao.getTaskById('owner-b', 'task-a'), isNull);
    expect(
      await database.taskDao.updateTask(
        TasksCompanion(
          id: const Value('task-a'),
          ownerId: const Value('owner-b'),
          title: const Value('Changed by another owner'),
        ),
      ),
      isFalse,
    );
    expect(
      await database.taskDao.softDeleteTask('owner-b', 'task-a', 20),
      isFalse,
    );

    final task = await database.taskDao.getTaskById('owner-a', 'task-a');
    expect(task?.task.title, 'Task');
  });

  test('rejects cross-owner references and replacement writes', () async {
    await database
        .into(database.categories)
        .insert(_category('category-a', ownerId: 'owner-a', name: 'Owner A'));
    await database
        .into(database.categories)
        .insert(_category('category-b', ownerId: 'owner-b', name: 'Owner B'));
    await database
        .into(database.tags)
        .insert(_tag('tag-a', ownerId: 'owner-a', name: 'Owner A'));
    await database
        .into(database.tags)
        .insert(_tag('tag-b', ownerId: 'owner-b', name: 'Owner B'));
    await database
        .into(database.recurrenceSeries)
        .insert(_series('series-b', ownerId: 'owner-b'));

    await expectLater(
      database.taskDao.insertTask(
        _task('invalid-task', ownerId: 'owner-a', categoryId: 'category-b'),
      ),
      throwsA(isA<StateError>()),
    );
    await expectLater(
      database.recurrenceDao.insertSeries(
        _series('invalid-series', ownerId: 'owner-a', categoryId: 'category-b'),
      ),
      throwsA(isA<StateError>()),
    );

    await database.taskDao.insertTask(_task('task-a', ownerId: 'owner-a'));
    await database.taskDao.insertTask(_task('task-b', ownerId: 'owner-b'));

    await expectLater(
      database.taskDao.updateTask(
        TasksCompanion(
          id: const Value('task-a'),
          ownerId: const Value('owner-a'),
          recurrenceSeriesId: const Value('series-b'),
        ),
      ),
      throwsA(isA<StateError>()),
    );
    await expectLater(
      database.recurrenceDao.insertException(
        _recurrenceException(
          'exception-a',
          ownerId: 'owner-a',
          seriesId: 'series-b',
        ),
      ),
      throwsA(isA<StateError>()),
    );

    await expectLater(
      database.taskDao.insertSubtask(
        _subtask('subtask-b', ownerId: 'owner-b', taskId: 'task-a'),
      ),
      throwsA(isA<StateError>()),
    );

    await expectLater(
      database.taskDao.setTaskTags('owner-a', 'task-a', ['tag-b']),
      throwsA(isA<StateError>()),
    );
    expect(await database.taskDao.getTaskTagIds('owner-a', 'task-a'), isEmpty);

    await expectLater(
      database.reminderDao.insertReminder(
        _reminder('reminder-a', ownerId: 'owner-a', taskId: 'task-b'),
      ),
      throwsA(isA<StateError>()),
    );
    await expectLater(
      database.alarmDao.insertAlarm(
        _alarm('alarm-a', ownerId: 'owner-a', taskId: 'task-b'),
      ),
      throwsA(isA<StateError>()),
    );
    await database.reminderDao.insertReminder(
      _reminder('reminder-valid', ownerId: 'owner-a', taskId: 'task-a'),
    );
    await expectLater(
      database.reminderDao.updateReminder(
        _reminder('reminder-valid', ownerId: 'owner-a', taskId: 'task-b'),
      ),
      throwsA(isA<StateError>()),
    );
    await database.alarmDao.insertAlarm(
      _alarm('alarm-valid', ownerId: 'owner-a', taskId: 'task-a'),
    );
    await expectLater(
      database.alarmDao.updateAlarm(
        _alarm('alarm-valid', ownerId: 'owner-a', taskId: 'task-b'),
      ),
      throwsA(isA<StateError>()),
    );

    await database
        .into(database.routines)
        .insert(_routine('routine-b', ownerId: 'owner-b'));
    await expectLater(
      database.routineDao.insertStep(
        _routineStep('step-a', ownerId: 'owner-a', routineId: 'routine-b'),
      ),
      throwsA(isA<StateError>()),
    );
    await database
        .into(database.routines)
        .insert(_routine('routine-a', ownerId: 'owner-a'));
    await database.routineDao.insertStep(
      _routineStep('step-a', ownerId: 'owner-a', routineId: 'routine-a'),
    );
    expect(
      await database.routineDao.updateStep(
        _routineStep('step-a', ownerId: 'owner-b', routineId: 'routine-b'),
      ),
      isFalse,
    );
    await expectLater(
      database.routineDao.upsertDailyStatus(
        _routineStatus('status-a', ownerId: 'owner-a', routineId: 'routine-b'),
      ),
      throwsA(isA<StateError>()),
    );
    await expectLater(
      database.historyDao.addTaskHistoryEntry(
        _taskHistory('history-a', ownerId: 'owner-a', taskId: 'task-b'),
      ),
      throwsA(isA<StateError>()),
    );
    await database.alarmDao.insertAlarm(
      _alarm('alarm-b', ownerId: 'owner-b', taskId: 'task-b'),
    );
    await database.reminderDao.insertReminder(
      _reminder('reminder-b', ownerId: 'owner-b', taskId: 'task-b'),
    );
    await expectLater(
      database.historyDao.addAlarmHistoryEntry(
        _alarmHistory(
          'alarm-history-a',
          ownerId: 'owner-a',
          alarmId: 'alarm-b',
        ),
      ),
      throwsA(isA<StateError>()),
    );
    await expectLater(
      database.historyDao.addReminderHistoryEntry(
        _reminderHistory(
          'reminder-history-a',
          ownerId: 'owner-a',
          reminderId: 'reminder-b',
        ),
      ),
      throwsA(isA<StateError>()),
    );

    expect(
      await database.categoryDao.updateCategory(
        CategoriesCompanion(
          id: const Value('category-a'),
          ownerId: const Value('owner-b'),
          name: const Value('Cross-owner edit'),
        ),
      ),
      isFalse,
    );
    expect(
      await database.tagDao.updateTag(
        TagsCompanion(
          id: const Value('tag-a'),
          ownerId: const Value('owner-b'),
          name: const Value('Cross-owner edit'),
        ),
      ),
      isFalse,
    );
    expect(
      (await database.categoryDao.getCategory('owner-a', 'category-a'))?.name,
      'Owner A',
    );
    expect((await database.tagDao.getTag('owner-a', 'tag-a'))?.name, 'Owner A');
  });

  test('file-backed database reopens with intact owner-scoped data', () async {
    await database.close();
    databaseClosed = true;
    final directory = await Directory.systemTemp.createTemp('daylife-db-');
    final file = File('${directory.path}${Platform.pathSeparator}persist.db');
    final firstOpen = AppDatabase(NativeDatabase(file));
    var firstOpenClosed = false;
    try {
      await firstOpen.taskDao.insertTask(
        _task('guest-task', ownerId: '__guest__'),
      );
      await firstOpen.taskDao.insertTask(
        _task('account-task', ownerId: 'account-a'),
      );
      await firstOpen.close();
      firstOpenClosed = true;

      final reopened = AppDatabase(NativeDatabase(file));
      try {
        expect(
          (await reopened.taskDao.getTaskById(
            '__guest__',
            'guest-task',
          ))?.task.ownerId,
          '__guest__',
        );
        expect(
          (await reopened.taskDao.getTaskById(
            'account-a',
            'account-task',
          ))?.task.ownerId,
          'account-a',
        );
        expect(
          await reopened.taskDao.getTaskById('account-a', 'guest-task'),
          isNull,
        );
        final integrity = await reopened
            .customSelect('PRAGMA integrity_check')
            .getSingle();
        expect(integrity.read<String>('integrity_check'), 'ok');
        final foreignKeyViolations = await reopened
            .customSelect('PRAGMA foreign_key_check')
            .get();
        expect(foreignKeyViolations, isEmpty);
        final journalMode = await reopened
            .customSelect('PRAGMA journal_mode')
            .getSingle();
        expect(journalMode.read<String>('journal_mode').toLowerCase(), 'wal');
        final foreignKeys = await reopened
            .customSelect('PRAGMA foreign_keys')
            .getSingle();
        expect(foreignKeys.read<int>('foreign_keys'), 1);
        final busyTimeout = await reopened
            .customSelect('PRAGMA busy_timeout')
            .getSingle();
        expect(busyTimeout.read<int>('timeout'), 5000);
        final synchronous = await reopened
            .customSelect('PRAGMA synchronous')
            .getSingle();
        expect(synchronous.read<int>('synchronous'), 1);
      } finally {
        await reopened.close();
      }
    } finally {
      if (!firstOpenClosed) await firstOpen.close();
      await directory.delete(recursive: true);
    }
  });

  test(
    'current owner provider updates cached task queries on account switch',
    () async {
      final session = AuthSessionController.forTesting(
        authenticated: true,
        guest: true,
      );
      final container = ProviderContainer(
        overrides: [
          authSessionControllerProvider.overrideWith((ref) => session),
          appDatabaseProvider.overrideWith((ref) => database),
        ],
      );
      final ownerSubscription = container.listen(
        currentOwnerIdProvider,
        (previous, next) {},
        fireImmediately: true,
      );
      addTearDown(() {
        ownerSubscription.close();
        container.dispose();
      });

      await database.taskDao.insertTask(
        _task('guest-task', ownerId: '__guest__'),
      );
      await database.taskDao.insertTask(
        _task('account-task', ownerId: '__test_user__'),
      );
      expect(container.read(currentOwnerIdProvider), '__guest__');
      expect(
        container.read(databaseConnectionProvider).currentOwnerId,
        '__guest__',
      );
      expect(
        (await container.read(taskByIdProvider('guest-task').future))?.id,
        'guest-task',
      );

      await session.exitGuestMode();

      expect(container.read(currentOwnerIdProvider), '__test_user__');
      expect(
        container.read(databaseConnectionProvider).currentOwnerId,
        '__test_user__',
      );
      expect(
        await container.read(taskByIdProvider('guest-task').future),
        isNull,
      );
      expect(
        (await container.read(taskByIdProvider('account-task').future))?.id,
        'account-task',
      );
    },
  );
}

TasksCompanion _task(String id, {required String ownerId, String? categoryId}) {
  return TasksCompanion(
    id: Value(id),
    ownerId: Value(ownerId),
    title: const Value('Task'),
    categoryId: Value(categoryId),
    recurrenceSeriesId: const Value(null),
    date: const Value(1),
    createdAt: const Value(1),
    updatedAt: const Value(1),
  );
}

CategoriesCompanion _category(
  String id, {
  required String ownerId,
  required String name,
}) {
  return CategoriesCompanion(
    id: Value(id),
    ownerId: Value(ownerId),
    name: Value(name),
    color: const Value(1),
    createdAt: const Value(1),
    updatedAt: const Value(1),
  );
}

TagsCompanion _tag(String id, {required String ownerId, required String name}) {
  return TagsCompanion(
    id: Value(id),
    ownerId: Value(ownerId),
    name: Value(name),
    createdAt: const Value(1),
    updatedAt: const Value(1),
  );
}

RecurrenceSeriesCompanion _series(
  String id, {
  required String ownerId,
  String? categoryId,
}) {
  return RecurrenceSeriesCompanion(
    id: Value(id),
    ownerId: Value(ownerId),
    frequency: const Value(0),
    startDate: const Value(1),
    title: const Value('Series'),
    categoryId: Value(categoryId),
    createdAt: const Value(1),
    updatedAt: const Value(1),
  );
}

RecurrenceExceptionsCompanion _recurrenceException(
  String id, {
  required String ownerId,
  required String seriesId,
}) {
  return RecurrenceExceptionsCompanion(
    id: Value(id),
    ownerId: Value(ownerId),
    seriesId: Value(seriesId),
    occurrenceDate: const Value(1),
    createdAt: const Value(1),
  );
}

SubtasksCompanion _subtask(
  String id, {
  required String ownerId,
  required String taskId,
}) {
  return SubtasksCompanion(
    id: Value(id),
    ownerId: Value(ownerId),
    taskId: Value(taskId),
    title: const Value('Subtask'),
    createdAt: const Value(1),
    updatedAt: const Value(1),
  );
}

RemindersCompanion _reminder(
  String id, {
  required String ownerId,
  required String taskId,
}) {
  return RemindersCompanion(
    id: Value(id),
    ownerId: Value(ownerId),
    taskId: Value(taskId),
    triggerAt: const Value(1),
    osNotificationId: const Value(1),
    createdAt: const Value(1),
    updatedAt: const Value(1),
  );
}

AlarmsCompanion _alarm(
  String id, {
  required String ownerId,
  required String taskId,
}) {
  return AlarmsCompanion(
    id: Value(id),
    ownerId: Value(ownerId),
    taskId: Value(taskId),
    triggerAt: const Value(1),
    osAlarmId: const Value(1),
    createdAt: const Value(1),
    updatedAt: const Value(1),
  );
}

RoutinesCompanion _routine(String id, {required String ownerId}) {
  return RoutinesCompanion(
    id: Value(id),
    ownerId: Value(ownerId),
    name: const Value('Routine'),
    type: const Value(0),
    startTimeMinutes: const Value(0),
    endTimeMinutes: const Value(60),
    createdAt: const Value(1),
    updatedAt: const Value(1),
  );
}

RoutineStepsCompanion _routineStep(
  String id, {
  required String ownerId,
  required String routineId,
}) {
  return RoutineStepsCompanion(
    id: Value(id),
    ownerId: Value(ownerId),
    routineId: Value(routineId),
    title: const Value('Step'),
    createdAt: const Value(1),
    updatedAt: const Value(1),
  );
}

RoutineDailyStatusCompanion _routineStatus(
  String id, {
  required String ownerId,
  required String routineId,
}) {
  return RoutineDailyStatusCompanion(
    id: Value(id),
    ownerId: Value(ownerId),
    routineId: Value(routineId),
    date: const Value(1),
    createdAt: const Value(1),
    updatedAt: const Value(1),
  );
}

TaskHistoryCompanion _taskHistory(
  String id, {
  required String ownerId,
  required String taskId,
}) {
  return TaskHistoryCompanion(
    id: Value(id),
    ownerId: Value(ownerId),
    taskId: Value(taskId),
    toStatus: const Value(0),
    changedAt: const Value(1),
    createdAt: const Value(1),
  );
}

AlarmHistoryCompanion _alarmHistory(
  String id, {
  required String ownerId,
  required String alarmId,
}) {
  return AlarmHistoryCompanion(
    id: Value(id),
    ownerId: Value(ownerId),
    alarmId: Value(alarmId),
    event: const Value(0),
    occurredAt: const Value(1),
    createdAt: const Value(1),
  );
}

ReminderHistoryCompanion _reminderHistory(
  String id, {
  required String ownerId,
  required String reminderId,
}) {
  return ReminderHistoryCompanion(
    id: Value(id),
    ownerId: Value(ownerId),
    reminderId: Value(reminderId),
    event: const Value(0),
    occurredAt: const Value(1),
    createdAt: const Value(1),
  );
}
