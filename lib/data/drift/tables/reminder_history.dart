// lib/data/drift/tables/reminder_history.dart
// Reminder history table definition

import 'package:drift/drift.dart';
import 'reminders.dart';

@DataClassName('ReminderHistoryData')
class ReminderHistory extends Table {
  TextColumn get id => text().withLength(min: 1, max: 36)();
  TextColumn get ownerId => text().withLength(min: 1, max: 128)();
  TextColumn get reminderId => text()
      .withLength(min: 1, max: 36)
      .references(Reminders, #id, onDelete: KeyAction.cascade)();

  IntColumn get event => integer()();
  IntColumn get occurredAt => integer()();
  TextColumn get metadata => text().nullable()();

  IntColumn get createdAt => integer()();

  @override
  Set<Column> get primaryKey => {id};

}