// lib/data/mappers/settings_mapper.dart
// Settings mapper

import 'package:drift/drift.dart';
import 'package:day_life/data/drift/database.dart';
import 'package:day_life/domain/entities/settings.dart';

class SettingsMapper {
  static AppSettingsEntity toEntity(AppSettingsData s) => AppSettingsEntity(
    ownerId: s.ownerId,
    themeMode: ThemeModeEntity.fromInt(s.themeMode),
    weekStartDay: s.weekStartDay,
    defaultReminderOffsets: s.defaultReminderOffsets != null
        ? List<int>.from(s.defaultReminderOffsets!.split(',').map(int.parse))
        : [5, 10, 15, 30, 60],
    reminderSound: s.reminderSound,
    reminderVibration: s.reminderVibration,
    alarmSound: s.alarmSound,
    alarmVibration: s.alarmVibration,
    completionConfirmation: s.completionConfirmation,
    streakThreshold: s.streakThreshold,
    gracePeriodMinutes: s.gracePeriodMinutes,
    maxSnoozeCount: s.maxSnoozeCount,
    createdAt: s.createdAt,
    updatedAt: s.updatedAt,
  );

  static AppSettingsCompanion toCompanion(AppSettingsEntity entity) =>
      AppSettingsCompanion(
        ownerId: Value(entity.ownerId),
        themeMode: Value(entity.themeMode.value),
        weekStartDay: Value(entity.weekStartDay),
        defaultReminderOffsets: Value(entity.defaultReminderOffsets.join(',')),
        reminderSound: Value(entity.reminderSound),
        reminderVibration: Value(entity.reminderVibration),
        alarmSound: Value(entity.alarmSound),
        alarmVibration: Value(entity.alarmVibration),
        completionConfirmation: Value(entity.completionConfirmation),
        streakThreshold: Value(entity.streakThreshold),
        gracePeriodMinutes: Value(entity.gracePeriodMinutes),
        maxSnoozeCount: Value(entity.maxSnoozeCount),
        createdAt: Value(entity.createdAt),
        updatedAt: Value(entity.updatedAt),
      );

  static BackupMetadataEntity toBackupEntity(BackupMetadataData b) =>
      BackupMetadataEntity(
        id: b.id,
        ownerId: b.ownerId,
        schemaVersion: b.schemaVersion,
        appVersion: b.appVersion,
        exportedAt: b.exportedAt,
        checksum: b.checksum,
        dataJson: b.dataJson,
        createdAt: b.createdAt,
      );

  static BackupMetadataCompanion toBackupCompanion(
    BackupMetadataEntity entity,
  ) => BackupMetadataCompanion(
    id: Value(entity.id),
    ownerId: Value(entity.ownerId),
    schemaVersion: Value(entity.schemaVersion),
    appVersion: Value(entity.appVersion),
    exportedAt: Value(entity.exportedAt),
    checksum: Value(entity.checksum),
    dataJson: Value(entity.dataJson),
    createdAt: Value(entity.createdAt),
  );
}
