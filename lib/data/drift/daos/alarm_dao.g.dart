// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'alarm_dao.dart';

// ignore_for_file: type=lint
mixin _$AlarmDaoMixin on DatabaseAccessor<AppDatabase> {
  $CategoriesTable get categories => attachedDatabase.categories;
  $RecurrenceSeriesTable get recurrenceSeries =>
      attachedDatabase.recurrenceSeries;
  $TasksTable get tasks => attachedDatabase.tasks;
  $AlarmsTable get alarms => attachedDatabase.alarms;
  AlarmDaoManager get managers => AlarmDaoManager(this);
}

class AlarmDaoManager {
  final _$AlarmDaoMixin _db;
  AlarmDaoManager(this._db);
  $$CategoriesTableTableManager get categories =>
      $$CategoriesTableTableManager(_db.attachedDatabase, _db.categories);
  $$RecurrenceSeriesTableTableManager get recurrenceSeries =>
      $$RecurrenceSeriesTableTableManager(
        _db.attachedDatabase,
        _db.recurrenceSeries,
      );
  $$TasksTableTableManager get tasks =>
      $$TasksTableTableManager(_db.attachedDatabase, _db.tasks);
  $$AlarmsTableTableManager get alarms =>
      $$AlarmsTableTableManager(_db.attachedDatabase, _db.alarms);
}
