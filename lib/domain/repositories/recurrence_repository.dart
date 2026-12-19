// lib/domain/repositories/recurrence_repository.dart
// Recurrence repository interface

import 'package:day_life/domain/entities/recurrence.dart';

abstract class RecurrenceRepository {
  Stream<List<RecurrenceSeriesEntity>> watchAllSeries(String ownerId);
  Future<List<RecurrenceSeriesEntity>> getAllSeries(String ownerId);
  Future<RecurrenceSeriesEntity?> getSeries(String ownerId, String id);
  Future<String> createSeries(RecurrenceSeriesEntity series);
  Future<void> updateSeries(RecurrenceSeriesEntity series);
  Future<void> deleteSeries(String ownerId, String id);

  // Exceptions
  Future<List<RecurrenceExceptionEntity>> getExceptionsForSeries(String ownerId, String seriesId);
  Future<RecurrenceExceptionEntity?> getException(String ownerId, String seriesId, int occurrenceDate);
  Future<String> createException(RecurrenceExceptionEntity exception);
  Future<void> updateException(RecurrenceExceptionEntity exception);
  Future<void> deleteException(String ownerId, String id);
  Future<void> upsertException(RecurrenceExceptionEntity exception);

  // Materialization helpers
  Future<bool> isOccurrenceDeleted(String ownerId, String seriesId, int occurrenceDate);
  Future<RecurrenceExceptionEntity?> getOverrideForOccurrence(String ownerId, String seriesId, int occurrenceDate);
}