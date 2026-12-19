// lib/presentation/providers/repository_providers.dart
// Riverpod providers for repositories and database

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:day_life/data/drift/database.dart';
import 'package:day_life/data/drift/daos/task_dao.dart';
import 'package:day_life/data/drift/daos/category_dao.dart';
import 'package:day_life/data/drift/daos/tag_dao.dart';
import 'package:day_life/data/drift/daos/reminder_dao.dart';
import 'package:day_life/data/drift/daos/alarm_dao.dart';
import 'package:day_life/data/drift/daos/routine_dao.dart';
import 'package:day_life/data/drift/daos/recurrence_dao.dart';
import 'package:day_life/data/drift/daos/history_dao.dart';
import 'package:day_life/data/drift/daos/settings_dao.dart';
import 'package:day_life/data/repositories/task_repository_impl.dart';
import 'package:day_life/data/repositories/category_repository_impl.dart';
import 'package:day_life/data/repositories/tag_repository_impl.dart';
import 'package:day_life/data/repositories/reminder_repository_impl.dart';
import 'package:day_life/data/repositories/alarm_repository_impl.dart';
import 'package:day_life/data/repositories/routine_repository_impl.dart';
import 'package:day_life/data/repositories/recurrence_repository_impl.dart';
import 'package:day_life/data/repositories/history_repository_impl.dart';
import 'package:day_life/data/repositories/settings_repository_impl.dart';
import 'package:day_life/core/database/database_connection.dart';
import 'package:day_life/core/services/current_owner_provider.dart';
import 'package:day_life/domain/repositories/task_repository.dart';
import 'package:day_life/domain/repositories/category_repository.dart';
import 'package:day_life/domain/repositories/tag_repository.dart';
import 'package:day_life/domain/repositories/reminder_repository.dart';
import 'package:day_life/domain/repositories/alarm_repository.dart';
import 'package:day_life/domain/repositories/routine_repository.dart';
import 'package:day_life/domain/repositories/recurrence_repository.dart';
import 'package:day_life/domain/repositories/history_repository.dart';
import 'package:day_life/domain/repositories/settings_repository.dart';

// Database
final appDatabaseProvider = Provider<AppDatabase>((ref) {
  final db = AppDatabase();
  ref.onDispose(() => db.close());
  return db;
});

// Database connection wrapper with ownerId
final databaseConnectionProvider = Provider<DatabaseConnection>((ref) {
  final db = ref.watch(appDatabaseProvider);
  final connection = DatabaseConnection(db)
    ..setOwnerId(ref.watch(currentOwnerIdProvider));
  return connection;
});

// Task repository
final taskDaoProvider = Provider<TaskDao>((ref) {
  final db = ref.watch(appDatabaseProvider);
  return TaskDao(db);
});

final taskRepositoryProvider = Provider<TaskRepository>((ref) {
  final taskDao = ref.watch(taskDaoProvider);
  final reminderDao = ref.watch(reminderDaoProvider);
  final alarmDao = ref.watch(alarmDaoProvider);
  return TaskRepositoryImpl(taskDao, reminderDao, alarmDao);
});

// Category repository
final categoryDaoProvider = Provider<CategoryDao>((ref) {
  final db = ref.watch(appDatabaseProvider);
  return CategoryDao(db);
});

final categoryRepositoryProvider = Provider<CategoryRepository>((ref) {
  final dao = ref.watch(categoryDaoProvider);
  return CategoryRepositoryImpl(dao);
});

// Tag repository
final tagDaoProvider = Provider<TagDao>((ref) {
  final db = ref.watch(appDatabaseProvider);
  return TagDao(db);
});

final tagRepositoryProvider = Provider<TagRepository>((ref) {
  final dao = ref.watch(tagDaoProvider);
  return TagRepositoryImpl(dao);
});

// Reminder repository
final reminderDaoProvider = Provider<ReminderDao>((ref) {
  final db = ref.watch(appDatabaseProvider);
  return ReminderDao(db);
});

final reminderRepositoryProvider = Provider<ReminderRepository>((ref) {
  final dao = ref.watch(reminderDaoProvider);
  return ReminderRepositoryImpl(dao);
});

// Alarm repository
final alarmDaoProvider = Provider<AlarmDao>((ref) {
  final db = ref.watch(appDatabaseProvider);
  return AlarmDao(db);
});

final alarmRepositoryProvider = Provider<AlarmRepository>((ref) {
  final dao = ref.watch(alarmDaoProvider);
  return AlarmRepositoryImpl(dao);
});

// Routine repository
final routineDaoProvider = Provider<RoutineDao>((ref) {
  final db = ref.watch(appDatabaseProvider);
  return RoutineDao(db);
});

final routineRepositoryProvider = Provider<RoutineRepository>((ref) {
  final dao = ref.watch(routineDaoProvider);
  return RoutineRepositoryImpl(dao);
});

// Recurrence repository
final recurrenceDaoProvider = Provider<RecurrenceDao>((ref) {
  final db = ref.watch(appDatabaseProvider);
  return RecurrenceDao(db);
});

final recurrenceRepositoryProvider = Provider<RecurrenceRepository>((ref) {
  final dao = ref.watch(recurrenceDaoProvider);
  return RecurrenceRepositoryImpl(dao);
});

// History repository
final historyDaoProvider = Provider<HistoryDao>((ref) {
  final db = ref.watch(appDatabaseProvider);
  return HistoryDao(db);
});

final historyRepositoryProvider = Provider<HistoryRepository>((ref) {
  final dao = ref.watch(historyDaoProvider);
  return HistoryRepositoryImpl(dao);
});

// Settings repository
final settingsDaoProvider = Provider<SettingsDao>((ref) {
  final db = ref.watch(appDatabaseProvider);
  return SettingsDao(db);
});

final settingsRepositoryProvider = Provider<SettingsRepository>((ref) {
  final dao = ref.watch(settingsDaoProvider);
  return SettingsRepositoryImpl(dao);
});
