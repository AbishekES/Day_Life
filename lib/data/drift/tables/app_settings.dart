// lib/data/drift/tables/app_settings.dart
// App settings table definition (per-owner preferences)

import 'package:drift/drift.dart';

@DataClassName('AppSettingsData')
class AppSettings extends Table {
  TextColumn get ownerId => text().withLength(min: 1, max: 128)();

  IntColumn get themeMode => integer().withDefault(Constant(0))();
  IntColumn get weekStartDay => integer().withDefault(Constant(1))();
  TextColumn get defaultReminderOffsets => text().nullable()();
  TextColumn get reminderSound => text().nullable()();
  BoolColumn get reminderVibration => boolean().withDefault(Constant(true))();
  TextColumn get alarmSound => text().nullable()();
  BoolColumn get alarmVibration => boolean().withDefault(Constant(true))();
  BoolColumn get completionConfirmation => boolean().withDefault(Constant(true))();
  IntColumn get streakThreshold => integer().withDefault(Constant(70))();
  IntColumn get gracePeriodMinutes => integer().withDefault(Constant(15))();
  IntColumn get maxSnoozeCount => integer().withDefault(Constant(3))();

  IntColumn get createdAt => integer()();
  IntColumn get updatedAt => integer()();

  @override
  Set<Column> get primaryKey => {ownerId};
}