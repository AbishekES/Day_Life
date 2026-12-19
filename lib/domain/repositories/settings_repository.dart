// lib/domain/repositories/settings_repository.dart
// Settings repository interface

import 'package:day_life/domain/entities/settings.dart';

abstract class SettingsRepository {
  // App Settings
  Future<AppSettingsEntity?> getSettings(String ownerId);
  Future<void> upsertSettings(AppSettingsEntity settings);
  Future<void> updateThemeMode(String ownerId, ThemeModeEntity themeMode);
  Future<void> updateWeekStartDay(String ownerId, int weekStartDay);

  // Backup Metadata
  Future<void> addBackupMetadata(BackupMetadataEntity metadata);
  Future<List<BackupMetadataEntity>> getBackupsForOwner(String ownerId);
  Future<BackupMetadataEntity?> getLatestBackup(String ownerId);

  // OS Trigger Sequence
  Future<int> getNextNotificationId(String ownerId);
  Future<int> getNextAlarmId(String ownerId);
}