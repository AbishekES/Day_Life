// lib/data/drift/tables/alarms.dart
// Alarms table definition

import 'package:drift/drift.dart';
import 'tasks.dart';

@DataClassName('AlarmsData')
class Alarms extends Table {
  TextColumn get id => text().withLength(min: 1, max: 36)();
  TextColumn get ownerId => text().withLength(min: 1, max: 128)();
  TextColumn get taskId => text()
      .nullable()
      .references(Tasks, #id, onDelete: KeyAction.cascade)();

  IntColumn get triggerAt => integer()();
  IntColumn get repeatDaysMask => integer().withDefault(Constant(0))();
  BoolColumn get isEnabled => boolean().withDefault(Constant(true))();

  IntColumn get osAlarmId => integer()();
  IntColumn get alarmType => integer().withDefault(Constant(0))();

  TextColumn get sound => text().nullable()();
  BoolColumn get vibration => boolean().withDefault(Constant(true))();
  RealColumn get volume => real().withDefault(Constant(1.0))();
  IntColumn get durationSeconds => integer().withDefault(Constant(30))();
  BoolColumn get autoSilence => boolean().withDefault(Constant(true))();

  IntColumn get status => integer().withDefault(Constant(0))();
  IntColumn get snoozeCount => integer().withDefault(Constant(0))();
  IntColumn get maxSnoozeCount => integer().withDefault(Constant(3))();

  IntColumn get createdAt => integer()();
  IntColumn get updatedAt => integer()();

  @override
  Set<Column> get primaryKey => {id};

  @override
  List<Set<Column>> get uniqueKeys => [
    {ownerId, osAlarmId},
  ];

}