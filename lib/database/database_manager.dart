import 'dart:io';

import 'package:drift/native.dart' show NativeDatabase;
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import 'app_database.dart';

/// Owns the app's [AppDatabase] instances (offline-first data isolation: one
/// SQLite file per user).
///
/// A signed-in user's data lives in `daylife_<uid>.db`.
class DatabaseManager {
  DatabaseManager();

  AppDatabase? _db;
  String _dbId = '';

  /// The database the app currently uses. Null until [open] has been called.
  AppDatabase? get current => _db;

  /// The id the current database was opened for (empty before [open]).
  String get currentId => _dbId;

  /// Opens the database for [userId]. When switching users the previous
  /// database is closed first.
  Future<AppDatabase> open(String userId) async {
    if (_db != null && _dbId == userId) return _db!;
    await _db?.close();
    _db = await DatabaseManager._openFile(userId);
    _dbId = userId;
    return _db!;
  }

  /// Closes the current database.
  Future<void> close() async {
    await _db?.close();
    _db = null;
    _dbId = '';
  }

  static Future<AppDatabase> _openFile(String userId) async {
    final dir = await getApplicationDocumentsDirectory();
    final file = File(p.join(dir.path, 'daylife_$userId.db'));
    final db = AppDatabase(NativeDatabase(file));
    // Open the connection so the schema is created eagerly.
    await db.doWhenOpened((_) => true);
    return db;
  }

  /// In-memory database for unit / widget tests.
  static AppDatabase openInMemory() => AppDatabase(NativeDatabase.memory());
}
