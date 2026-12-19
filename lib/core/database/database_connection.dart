// lib/core/database/database_connection.dart
// Database connection wrapper with ownerId enforcement

import 'package:day_life/data/drift/database.dart';

class DatabaseConnection {
  final AppDatabase _db;
  String _currentOwnerId = '__guest__';

  DatabaseConnection(this._db);

  String get currentOwnerId => _currentOwnerId;

  void setOwnerId(String ownerId) {
    _currentOwnerId = ownerId;
  }

  AppDatabase get database => _db;

  Future<T> transaction<T>(Future<T> Function() action) =>
      _db.transaction(action);

  // Close database
  Future<void> close() => _db.close();
}