// lib/data/drift/tables/reminders.dart
// Reminders table definition

import 'package:drift/drift.dart';
import 'tasks.dart';

@DataClassName('RemindersData')
class Reminders extends Table {
  TextColumn get id => text().withLength(min: 1, max: 36)();
  TextColumn get ownerId => text().withLength(min: 1, max: 128)();
  TextColumn get taskId => text()
      .withLength(min: 1, max: 36)
      .references(Tasks, #id, onDelete: KeyAction.cascade)();

  IntColumn get offsetMinutes => integer().nullable()();
  IntColumn get triggerAt => integer()();
  TextColumn get customTime => text().nullable()();

  IntColumn get osNotificationId => integer()();
  TextColumn get notificationChannel => text().nullable()();

  TextColumn get sound => text().nullable()();
  BoolColumn get vibration => boolean().withDefault(Constant(true))();
  IntColumn get snoozeCount => integer().withDefault(Constant(0))();
  IntColumn get maxSnoozeCount => integer().withDefault(Constant(3))();
  IntColumn get defaultSnoozeMinutes => integer().withDefault(Constant(10))();

  IntColumn get status => integer().withDefault(Constant(0))();

  IntColumn get createdAt => integer()();
  IntColumn get updatedAt => integer()();

  @override
  Set<Column> get primaryKey => {id};

  @override
  List<Set<Column>> get uniqueKeys => [
    {ownerId, osNotificationId},
  ];

}