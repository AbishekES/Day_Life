import 'dart:async' show unawaited;

import 'package:flutter/foundation.dart';

import '../data/event_repository.dart';
import '../data/reminder_repository.dart';
import '../data/routine_repository.dart';
import '../data/settings_repository.dart';
import '../data/task_repository.dart';
import '../database/app_database.dart';
import '../database/database_manager.dart';
import '../services/notification_service.dart';
import '../services/sync_service.dart';
import 'auth_provider.dart';

/// Binds the signed-in identity to its local database and exposes the
/// repositories the screens use.
///
/// Account based: every user has a private SQLite file
/// (`daylife_<uid>.db`); all features work offline against it.
class DataScope extends ChangeNotifier {
  DataScope(this.auth)
      : _manager = DatabaseManager(),
        _notifications = NotificationService();

  factory DataScope.test(AuthProvider auth) {
    final scope = DataScope(auth);
    scope._db = DatabaseManager.openInMemory();
    scope._openedFor = 'test';
    return scope;
  }

  final AuthProvider auth;
  final DatabaseManager _manager;
  final NotificationService _notifications;

  AppDatabase? _db;
  String _openedFor = '';

  /// The identity the current database is open for ('' when closed).
  String get currentId => _openedFor;

  /// True when the database is open and belongs to [userId].
  bool isOpenFor(String userId) => _db != null && _openedFor == userId;

  /// The current database. Valid after [ensureOpen] (guaranteed by the main
  /// shell); throws otherwise.
  AppDatabase get db => _db!;

  bool get isOpen => _db != null;

  TaskRepository get tasks => TaskRepository(db);
  RoutineRepository get routines => RoutineRepository(db);
  EventRepository get events => EventRepository(db);
  ReminderRepository get reminders =>
      ReminderRepository(db, _notifications);
  SettingsRepository get settings => SettingsRepository(db);
  SyncService get sync => SyncService(db);

  /// Opens (or keeps open) the database for the current identity and
  /// refreshes day-scoped state (today's routine instances, scheduled
  /// notifications).
  Future<AppDatabase> ensureOpen() async {
    final id = auth.userId;
    if (id == null) {
      throw StateError('DataScope.ensureOpen() called with no signed-in user');
    }
    if (_db != null && _openedFor == id) return _db!;
    _db = await _manager.open(id);
    _openedFor = id;
    await RoutineRepository(_db!).ensureToday();
    await ReminderRepository(_db!, _notifications).rescheduleAll();
    // Cloud builds: refresh from the cloud in the background (best effort).
    if (auth.cloudEnabled) unawaited(SyncService(_db!).syncNow());
    notifyListeners();
    return _db!;
  }

  /// Closes the current database (used on sign-out).
  Future<void> close() async {
    await _manager.close();
    _db = null;
    _openedFor = '';
    notifyListeners();
  }

  @override
  void dispose() {
    unawaited(_manager.close());
    super.dispose();
  }
}
