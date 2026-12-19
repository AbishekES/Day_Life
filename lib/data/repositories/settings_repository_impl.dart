// lib/data/repositories/settings_repository_impl.dart
// Settings repository implementation

import 'package:day_life/data/drift/daos/settings_dao.dart';
import 'package:day_life/data/mappers/settings_mapper.dart';
import 'package:day_life/domain/entities/settings.dart';
import 'package:day_life/domain/repositories/settings_repository.dart';

class SettingsRepositoryImpl implements SettingsRepository {
  final SettingsDao _dao;

  SettingsRepositoryImpl(this._dao);

  @override
  Future<AppSettingsEntity?> getSettings(String ownerId) {
    return _dao.getSettings(ownerId).then((s) => s != null ? SettingsMapper.toEntity(s) : null);
  }

  @override
  Future<void> upsertSettings(AppSettingsEntity settings) {
    return _dao.upsertSettings(SettingsMapper.toCompanion(settings));
  }

  @override
  Future<void> updateThemeMode(String ownerId, ThemeModeEntity themeMode) {
    return _dao.updateThemeMode(ownerId, themeMode.value);
  }

  @override
  Future<void> updateWeekStartDay(String ownerId, int weekStartDay) {
    return _dao.updateWeekStartDay(ownerId, weekStartDay);
  }

  @override
  Future<void> addBackupMetadata(BackupMetadataEntity metadata) {
    return _dao.addBackupMetadata(SettingsMapper.toBackupCompanion(metadata));
  }

  @override
  Future<List<BackupMetadataEntity>> getBackupsForOwner(String ownerId) {
    return _dao.getBackupsForOwner(ownerId)
        .then((list) => list.map(SettingsMapper.toBackupEntity).toList());
  }

  @override
  Future<BackupMetadataEntity?> getLatestBackup(String ownerId) {
    return _dao.getLatestBackup(ownerId)
        .then((b) => b != null ? SettingsMapper.toBackupEntity(b) : null);
  }

  @override
  Future<int> getNextNotificationId(String ownerId) {
    return _dao.getNextNotificationId(ownerId);
  }

  @override
  Future<int> getNextAlarmId(String ownerId) {
    return _dao.getNextAlarmId(ownerId);
  }
}