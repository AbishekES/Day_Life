// lib/data/drift/database.dart
// DayLife SQLite database using Drift
// Generated tables and DAOs for offline-first data persistence

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path_provider/path_provider.dart';

import 'dart:io';

import 'tables/categories.dart';
import 'tables/tags.dart';
import 'tables/tasks.dart';
import 'tables/subtasks.dart';
import 'tables/task_tags.dart';
import 'tables/recurrence_series.dart';
import 'tables/recurrence_exceptions.dart';
import 'tables/reminders.dart';
import 'tables/alarms.dart';
import 'tables/alarm_history.dart';
import 'tables/reminder_history.dart';
import 'tables/routines.dart';
import 'tables/routine_steps.dart';
import 'tables/routine_daily_status.dart';
import 'tables/routine_step_daily_status.dart';
import 'tables/task_history.dart';
import 'tables/app_settings.dart';
import 'tables/backup_metadata.dart';
import 'tables/os_trigger_sequence.dart';
import 'daos/category_dao.dart';
import 'daos/tag_dao.dart';
import 'daos/task_dao.dart';
import 'daos/subtask_dao.dart';
import 'daos/reminder_dao.dart';
import 'daos/alarm_dao.dart';
import 'daos/routine_dao.dart';
import 'daos/recurrence_dao.dart';
import 'daos/history_dao.dart';
import 'daos/settings_dao.dart';

part 'database.g.dart';

/// LazyDatabase wrapper to open the database asynchronously
LazyDatabase _openConnection() {
  return LazyDatabase(() async {
    final dbFolder = await getApplicationDocumentsDirectory();
    final file = File(
      '${dbFolder.path}${Platform.pathSeparator}daylife.sqlite3',
    );

    // Use NativeDatabase for better performance
    return NativeDatabase.createInBackground(file);
  });
}

@DriftDatabase(
  tables: [
    Categories,
    Tags,
    Tasks,
    Subtasks,
    TaskTags,
    RecurrenceSeries,
    RecurrenceExceptions,
    Reminders,
    Alarms,
    AlarmHistory,
    ReminderHistory,
    Routines,
    RoutineSteps,
    RoutineDailyStatus,
    RoutineStepDailyStatus,
    TaskHistory,
    AppSettings,
    BackupMetadata,
    OsTriggerSequence,
  ],
  daos: [
    CategoryDao,
    TagDao,
    TaskDao,
    SubtaskDao,
    ReminderDao,
    AlarmDao,
    RoutineDao,
    RecurrenceDao,
    HistoryDao,
    SettingsDao,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase([QueryExecutor? executor]) : super(executor ?? _openConnection());

  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (Migrator m) async {
      await m.createAll();
      // Enable foreign keys
      await customStatement('PRAGMA foreign_keys = ON');
      // WAL mode for better concurrency
      await customStatement('PRAGMA journal_mode = WAL');
      // Busy timeout for concurrent access
      await customStatement('PRAGMA busy_timeout = 5000');
      // Synchronous mode for durability
      await customStatement('PRAGMA synchronous = NORMAL');
    },
    onUpgrade: (Migrator m, int from, int to) async {
      // Future migrations will be added here
      // For now, we only have v1
      if (from < 1 && to >= 1) {
        await m.createAll();
        await customStatement('PRAGMA foreign_keys = ON');
        await customStatement('PRAGMA journal_mode = WAL');
        await customStatement('PRAGMA busy_timeout = 5000');
        await customStatement('PRAGMA synchronous = NORMAL');
      }
    },
    beforeOpen: (details) async {
      // Ensure pragmas are set on every open
      await customStatement('PRAGMA foreign_keys = ON');
      await customStatement('PRAGMA journal_mode = WAL');
      await customStatement('PRAGMA busy_timeout = 5000');
      await customStatement('PRAGMA synchronous = NORMAL');
    },
  );
}
