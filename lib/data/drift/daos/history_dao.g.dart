// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'history_dao.dart';

// ignore_for_file: type=lint
mixin _$HistoryDaoMixin on DatabaseAccessor<AppDatabase> {
  $CategoriesTable get categories => attachedDatabase.categories;
  $RecurrenceSeriesTable get recurrenceSeries =>
      attachedDatabase.recurrenceSeries;
  $TasksTable get tasks => attachedDatabase.tasks;
  $TaskHistoryTable get taskHistory => attachedDatabase.taskHistory;
  $AlarmsTable get alarms => attachedDatabase.alarms;
  $AlarmHistoryTable get alarmHistory => attachedDatabase.alarmHistory;
  $RemindersTable get reminders => attachedDatabase.reminders;
  $ReminderHistoryTable get reminderHistory => attachedDatabase.reminderHistory;
  HistoryDaoManager get managers => HistoryDaoManager(this);
}

class HistoryDaoManager {
  final _$HistoryDaoMixin _db;
  HistoryDaoManager(this._db);
  $$CategoriesTableTableManager get categories =>
      $$CategoriesTableTableManager(_db.attachedDatabase, _db.categories);
  $$RecurrenceSeriesTableTableManager get recurrenceSeries =>
      $$RecurrenceSeriesTableTableManager(
        _db.attachedDatabase,
        _db.recurrenceSeries,
      );
  $$TasksTableTableManager get tasks =>
      $$TasksTableTableManager(_db.attachedDatabase, _db.tasks);
  $$TaskHistoryTableTableManager get taskHistory =>
      $$TaskHistoryTableTableManager(_db.attachedDatabase, _db.taskHistory);
  $$AlarmsTableTableManager get alarms =>
      $$AlarmsTableTableManager(_db.attachedDatabase, _db.alarms);
  $$AlarmHistoryTableTableManager get alarmHistory =>
      $$AlarmHistoryTableTableManager(_db.attachedDatabase, _db.alarmHistory);
  $$RemindersTableTableManager get reminders =>
      $$RemindersTableTableManager(_db.attachedDatabase, _db.reminders);
  $$ReminderHistoryTableTableManager get reminderHistory =>
      $$ReminderHistoryTableTableManager(
        _db.attachedDatabase,
        _db.reminderHistory,
      );
}
