// lib/data/drift/tables/alarm_history.dart
// Alarm history table definition

import 'package:drift/drift.dart';
import 'alarms.dart';

@DataClassName('AlarmHistoryData')
class AlarmHistory extends Table {
  TextColumn get id => text().withLength(min: 1, max: 36)();
  TextColumn get ownerId => text().withLength(min: 1, max: 128)();
  TextColumn get alarmId => text()
      .withLength(min: 1, max: 36)
      .references(Alarms, #id, onDelete: KeyAction.cascade)();

  IntColumn get event => integer()();
  IntColumn get occurredAt => integer()();
  TextColumn get metadata => text().nullable()();

  IntColumn get createdAt => integer()();

  @override
  Set<Column> get primaryKey => {id};

}