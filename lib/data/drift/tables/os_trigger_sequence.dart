// Per-owner sequence for OS notification and alarm identifiers

import 'package:drift/drift.dart';

@DataClassName('OsTriggerSequenceData')
class OsTriggerSequence extends Table {
  TextColumn get ownerId => text().withLength(min: 1, max: 128)();
  IntColumn get nextNotificationId => integer().withDefault(const Constant(1))();
  IntColumn get nextAlarmId =>
      integer().withDefault(const Constant(1000000))();

  @override
  Set<Column> get primaryKey => {ownerId};
}
