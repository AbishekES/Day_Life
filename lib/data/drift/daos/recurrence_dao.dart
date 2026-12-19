// lib/data/drift/daos/recurrence_dao.dart
// Recurrence DAO

import 'package:drift/drift.dart';

import '../database.dart';
import '../tables/recurrence_series.dart';
import '../tables/recurrence_exceptions.dart';
import '../tables/categories.dart';

part 'recurrence_dao.g.dart';

@DriftAccessor(tables: [RecurrenceSeries, RecurrenceExceptions, Categories])
class RecurrenceDao extends DatabaseAccessor<AppDatabase>
    with _$RecurrenceDaoMixin {
  RecurrenceDao(super.db);

  // Watch all series for owner
  Stream<List<RecurrenceSeriesWithCategory>> watchAllSeries(String ownerId) {
    return (select(recurrenceSeries)
          ..where((s) => s.ownerId.equals(ownerId))
          ..orderBy([
            (s) =>
                OrderingTerm(expression: s.createdAt, mode: OrderingMode.desc),
          ]))
        .watch()
        .asyncMap((rows) => Future.wait(rows.map(_enrichSeries)));
  }

  // Get all series for owner
  Future<List<RecurrenceSeriesWithCategory>> getAllSeries(String ownerId) {
    return (select(recurrenceSeries)
          ..where((s) => s.ownerId.equals(ownerId))
          ..orderBy([
            (s) =>
                OrderingTerm(expression: s.createdAt, mode: OrderingMode.desc),
          ]))
        .get()
        .then((rows) => Future.wait(rows.map(_enrichSeries)));
  }

  // Get series by ID
  Future<RecurrenceSeriesWithCategory?> getSeries(String ownerId, String id) {
    return (select(recurrenceSeries)
          ..where((s) => s.ownerId.equals(ownerId) & s.id.equals(id)))
        .getSingleOrNull()
        .then((s) => s != null ? _enrichSeries(s) : null);
  }

  // Insert series
  Future<int> insertSeries(RecurrenceSeriesCompanion series) async {
    await _requireOwnedCategory(series.ownerId.value, series.categoryId.value);
    return into(recurrenceSeries).insert(series);
  }

  // Update series
  Future<bool> updateSeries(RecurrenceSeriesCompanion series) async {
    final id = series.id.value;
    final ownerId = series.ownerId.value;
    final existing =
        await (select(recurrenceSeries)
              ..where((row) => row.id.equals(id) & row.ownerId.equals(ownerId)))
            .getSingleOrNull();
    if (existing == null) return false;
    await _requireOwnedCategory(
      ownerId,
      series.categoryId.present ? series.categoryId.value : existing.categoryId,
    );
    final changed =
        await (update(recurrenceSeries)
              ..where((row) => row.id.equals(id) & row.ownerId.equals(ownerId)))
            .write(series);
    return changed > 0;
  }

  // Delete series
  Future<int> deleteSeries(String ownerId, String id) {
    return (delete(
      recurrenceSeries,
    )..where((s) => s.ownerId.equals(ownerId) & s.id.equals(id))).go();
  }

  // ============================================================
  // EXCEPTIONS
  // ============================================================

  Future<List<RecurrenceExceptionsData>> getExceptionsForSeries(
    String ownerId,
    String seriesId,
  ) {
    return (select(attachedDatabase.recurrenceExceptions)
          ..where(
            (e) => e.ownerId.equals(ownerId) & e.seriesId.equals(seriesId),
          )
          ..orderBy([(e) => OrderingTerm(expression: e.occurrenceDate)]))
        .get();
  }

  Future<RecurrenceExceptionsData?> getException(
    String ownerId,
    String seriesId,
    int occurrenceDate,
  ) {
    return (select(attachedDatabase.recurrenceExceptions)..where(
          (e) =>
              e.ownerId.equals(ownerId) &
              e.seriesId.equals(seriesId) &
              e.occurrenceDate.equals(occurrenceDate),
        ))
        .getSingleOrNull();
  }

  Future<int> insertException(RecurrenceExceptionsCompanion exception) async {
    await _validateExceptionReferences(
      exception.ownerId.value,
      exception.seriesId.value,
      exception.categoryId.value,
    );
    return into(attachedDatabase.recurrenceExceptions).insert(exception);
  }

  Future<bool> updateException(RecurrenceExceptionsCompanion exception) async {
    final id = exception.id.value;
    final ownerId = exception.ownerId.value;
    final existing =
        await (select(attachedDatabase.recurrenceExceptions)
              ..where((row) => row.id.equals(id) & row.ownerId.equals(ownerId)))
            .getSingleOrNull();
    if (existing == null) return false;

    await _validateExceptionReferences(
      ownerId,
      exception.seriesId.present ? exception.seriesId.value : existing.seriesId,
      exception.categoryId.present
          ? exception.categoryId.value
          : existing.categoryId,
    );
    final changed =
        await (update(attachedDatabase.recurrenceExceptions)
              ..where((row) => row.id.equals(id) & row.ownerId.equals(ownerId)))
            .write(exception);
    return changed > 0;
  }

  Future<int> deleteException(String ownerId, String id) => (delete(
    attachedDatabase.recurrenceExceptions,
  )..where((e) => e.ownerId.equals(ownerId) & e.id.equals(id))).go();

  // Upsert exception (for creating override or tombstone)
  Future<void> upsertException(RecurrenceExceptionsCompanion exception) async {
    final ownerId = exception.ownerId.value;
    final existing = await (select(
      attachedDatabase.recurrenceExceptions,
    )..where((row) => row.id.equals(exception.id.value))).getSingleOrNull();
    if (existing != null && existing.ownerId != ownerId) {
      throw StateError('Recurrence exception ID belongs to another owner.');
    }
    await _validateExceptionReferences(
      ownerId,
      exception.seriesId.value,
      exception.categoryId.value,
    );
    await into(attachedDatabase.recurrenceExceptions)
        .insertOnConflictUpdate(exception);
  }

  // ============================================================
  // MATERIALIZATION HELPERS
  // ============================================================

  // Check if an occurrence has a tombstone (deleted exception)
  Future<bool> isOccurrenceDeleted(
    String ownerId,
    String seriesId,
    int occurrenceDate,
  ) {
    return (select(attachedDatabase.recurrenceExceptions)..where(
          (e) =>
              e.ownerId.equals(ownerId) &
              e.seriesId.equals(seriesId) &
              e.occurrenceDate.equals(occurrenceDate) &
              e.isDeleted.equals(true),
        ))
        .get()
        .then((list) => list.isNotEmpty);
  }

  // Get override for occurrence (if any)
  Future<RecurrenceExceptionsData?> getOverrideForOccurrence(
    String ownerId,
    String seriesId,
    int occurrenceDate,
  ) {
    return (select(attachedDatabase.recurrenceExceptions)..where(
          (e) =>
              e.ownerId.equals(ownerId) &
              e.seriesId.equals(seriesId) &
              e.occurrenceDate.equals(occurrenceDate) &
              e.isDeleted.equals(false),
        ))
        .getSingleOrNull();
  }

  Future<RecurrenceSeriesWithCategory> _enrichSeries(
    RecurrenceSeriesData series,
  ) async {
    final category = series.categoryId != null
        ? await (select(categories)..where(
                (c) =>
                    c.ownerId.equals(series.ownerId) &
                    c.id.equals(series.categoryId!),
              ))
              .getSingleOrNull()
        : null;
    return (series: series, category: category);
  }

  Future<void> _validateExceptionReferences(
    String ownerId,
    String seriesId,
    String? categoryId,
  ) async {
    final series =
        await (select(recurrenceSeries)..where(
              (row) => row.ownerId.equals(ownerId) & row.id.equals(seriesId),
            ))
            .getSingleOrNull();
    if (series == null) {
      throw StateError('Recurrence series must belong to the exception owner.');
    }
    await _requireOwnedCategory(ownerId, categoryId);
  }

  Future<void> _requireOwnedCategory(String ownerId, String? categoryId) async {
    if (categoryId == null) return;
    final category =
        await (select(categories)..where(
              (row) => row.ownerId.equals(ownerId) & row.id.equals(categoryId),
            ))
            .getSingleOrNull();
    if (category == null) {
      throw StateError('Category must belong to the recurrence owner.');
    }
  }
}

typedef RecurrenceSeriesWithCategory = ({
  RecurrenceSeriesData series,
  CategoriesData? category,
});
