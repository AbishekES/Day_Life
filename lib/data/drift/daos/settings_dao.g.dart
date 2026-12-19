// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'settings_dao.dart';

// ignore_for_file: type=lint
mixin _$SettingsDaoMixin on DatabaseAccessor<AppDatabase> {
  $AppSettingsTable get appSettings => attachedDatabase.appSettings;
  $BackupMetadataTable get backupMetadata => attachedDatabase.backupMetadata;
  $OsTriggerSequenceTable get osTriggerSequence =>
      attachedDatabase.osTriggerSequence;
  SettingsDaoManager get managers => SettingsDaoManager(this);
}

class SettingsDaoManager {
  final _$SettingsDaoMixin _db;
  SettingsDaoManager(this._db);
  $$AppSettingsTableTableManager get appSettings =>
      $$AppSettingsTableTableManager(_db.attachedDatabase, _db.appSettings);
  $$BackupMetadataTableTableManager get backupMetadata =>
      $$BackupMetadataTableTableManager(
        _db.attachedDatabase,
        _db.backupMetadata,
      );
  $$OsTriggerSequenceTableTableManager get osTriggerSequence =>
      $$OsTriggerSequenceTableTableManager(
        _db.attachedDatabase,
        _db.osTriggerSequence,
      );
}
