// lib/data/drift/daos/settings_dao.dart
// Settings DAO

import 'package:drift/drift.dart';

import '../database.dart';
import '../tables/app_settings.dart';
import '../tables/backup_metadata.dart';
import '../tables/os_trigger_sequence.dart';

part 'settings_dao.g.dart';

@DriftAccessor(tables: [AppSettings, BackupMetadata, OsTriggerSequence])
class SettingsDao extends DatabaseAccessor<AppDatabase>
    with _$SettingsDaoMixin {
  SettingsDao(super.db);

  // ============================================================
  // APP SETTINGS
  // ============================================================

  Future<AppSettingsData?> getSettings(String ownerId) {
    return (select(
      appSettings,
    )..where((s) => s.ownerId.equals(ownerId))).getSingleOrNull();
  }

  Future<void> upsertSettings(AppSettingsCompanion settings) =>
      into(appSettings).insertOnConflictUpdate(settings);

  Future<void> updateThemeMode(String ownerId, int themeMode) {
    return (update(appSettings)..where((s) => s.ownerId.equals(ownerId))).write(
      AppSettingsCompanion(
        themeMode: Value(themeMode),
        updatedAt: Value(DateTime.now().millisecondsSinceEpoch),
      ),
    );
  }

  Future<void> updateWeekStartDay(String ownerId, int weekStartDay) {
    return (update(appSettings)..where((s) => s.ownerId.equals(ownerId))).write(
      AppSettingsCompanion(
        weekStartDay: Value(weekStartDay),
        updatedAt: Value(DateTime.now().millisecondsSinceEpoch),
      ),
    );
  }

  // ============================================================
  // BACKUP METADATA
  // ============================================================

  Future<void> addBackupMetadata(BackupMetadataCompanion metadata) =>
      into(attachedDatabase.backupMetadata).insert(metadata);

  Future<List<BackupMetadataData>> getBackupsForOwner(String ownerId) {
    return (select(attachedDatabase.backupMetadata)
          ..where((b) => b.ownerId.equals(ownerId))
          ..orderBy([
            (b) =>
                OrderingTerm(expression: b.exportedAt, mode: OrderingMode.desc),
          ]))
        .get();
  }

  Future<BackupMetadataData?> getLatestBackup(String ownerId) {
    return (select(attachedDatabase.backupMetadata)
          ..where((b) => b.ownerId.equals(ownerId))
          ..orderBy([
            (b) =>
                OrderingTerm(expression: b.exportedAt, mode: OrderingMode.desc),
          ])
          ..limit(1))
        .getSingleOrNull();
  }

  // ============================================================
  // OS TRIGGER SEQUENCE
  // ============================================================

  Future<int> getNextNotificationId(String ownerId) {
    return transaction(() async {
      final row = await (select(
        attachedDatabase.osTriggerSequence,
      )..where((s) => s.ownerId.equals(ownerId))).getSingleOrNull();

      int nextId;
      if (row == null) {
        nextId = 1;
        await into(attachedDatabase.osTriggerSequence).insert(
          OsTriggerSequenceCompanion(
            ownerId: Value(ownerId),
            nextNotificationId: Value(2),
            nextAlarmId: Value(1000001),
          ),
        );
      } else {
        nextId = row.nextNotificationId;
        await (update(
          attachedDatabase.osTriggerSequence,
        )..where((s) => s.ownerId.equals(ownerId))).write(
          OsTriggerSequenceCompanion(nextNotificationId: Value(nextId + 1)),
        );
      }

      // Validate 31-bit positive integer
      if (nextId > 0x7FFFFFFF) {
        await _compactNotificationIds(ownerId);
        return getNextNotificationId(ownerId);
      }
      return nextId;
    });
  }

  Future<int> getNextAlarmId(String ownerId) {
    return transaction(() async {
      final row = await (select(
        attachedDatabase.osTriggerSequence,
      )..where((s) => s.ownerId.equals(ownerId))).getSingleOrNull();

      int nextId;
      if (row == null) {
        nextId = 1000000;
        await into(attachedDatabase.osTriggerSequence).insert(
          OsTriggerSequenceCompanion(
            ownerId: Value(ownerId),
            nextNotificationId: Value(1),
            nextAlarmId: Value(1000001),
          ),
        );
      } else {
        nextId = row.nextAlarmId;
        await (update(attachedDatabase.osTriggerSequence)
              ..where((s) => s.ownerId.equals(ownerId)))
            .write(OsTriggerSequenceCompanion(nextAlarmId: Value(nextId + 1)));
      }
      return nextId;
    });
  }

  Future<void> _compactNotificationIds(String ownerId) async {
    // Reassign notification IDs to fill gaps
    // Note: This needs access to reminders table which is not in this DAO
    // This should be moved to a service that has access to the full database
  }
}
