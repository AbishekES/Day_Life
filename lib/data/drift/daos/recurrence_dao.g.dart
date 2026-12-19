// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'recurrence_dao.dart';

// ignore_for_file: type=lint
mixin _$RecurrenceDaoMixin on DatabaseAccessor<AppDatabase> {
  $CategoriesTable get categories => attachedDatabase.categories;
  $RecurrenceSeriesTable get recurrenceSeries =>
      attachedDatabase.recurrenceSeries;
  $RecurrenceExceptionsTable get recurrenceExceptions =>
      attachedDatabase.recurrenceExceptions;
  RecurrenceDaoManager get managers => RecurrenceDaoManager(this);
}

class RecurrenceDaoManager {
  final _$RecurrenceDaoMixin _db;
  RecurrenceDaoManager(this._db);
  $$CategoriesTableTableManager get categories =>
      $$CategoriesTableTableManager(_db.attachedDatabase, _db.categories);
  $$RecurrenceSeriesTableTableManager get recurrenceSeries =>
      $$RecurrenceSeriesTableTableManager(
        _db.attachedDatabase,
        _db.recurrenceSeries,
      );
  $$RecurrenceExceptionsTableTableManager get recurrenceExceptions =>
      $$RecurrenceExceptionsTableTableManager(
        _db.attachedDatabase,
        _db.recurrenceExceptions,
      );
}
