// Backup metadata table definition

import 'package:drift/drift.dart';

@DataClassName('BackupMetadataData')
class BackupMetadata extends Table {
  TextColumn get id => text().withLength(min: 1, max: 36)();
  TextColumn get ownerId => text().withLength(min: 1, max: 128)();
  IntColumn get schemaVersion => integer()();
  TextColumn get appVersion => text().withLength(min: 1, max: 32)();
  IntColumn get exportedAt => integer()();
  TextColumn get checksum => text().withLength(min: 64, max: 64)();
  TextColumn get dataJson => text()();
  IntColumn get createdAt => integer()();

  @override
  Set<Column> get primaryKey => {id};
}
