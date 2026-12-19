// lib/data/repositories/recurrence_repository_impl.dart
// Recurrence repository implementation

import 'package:day_life/data/drift/daos/recurrence_dao.dart';
import 'package:day_life/data/mappers/recurrence_mapper.dart';
import 'package:day_life/domain/entities/recurrence.dart';
import 'package:day_life/domain/repositories/recurrence_repository.dart';

class RecurrenceRepositoryImpl implements RecurrenceRepository {
  final RecurrenceDao _dao;

  RecurrenceRepositoryImpl(this._dao);

  @override
  Stream<List<RecurrenceSeriesEntity>> watchAllSeries(String ownerId) {
    return _dao.watchAllSeries(ownerId).map((list) => list.map((s) => RecurrenceMapper.toEntity(
      s.series,
      category: s.category,
    )).toList());
  }

  @override
  Future<List<RecurrenceSeriesEntity>> getAllSeries(String ownerId) {
    return _dao.getAllSeries(ownerId).then((list) => list.map((s) => RecurrenceMapper.toEntity(
      s.series,
      category: s.category,
    )).toList());
  }

  @override
  Future<RecurrenceSeriesEntity?> getSeries(String ownerId, String id) {
    return _dao.getSeries(ownerId, id).then((s) => s != null ? RecurrenceMapper.toEntity(
      s.series,
      category: s.category,
    ) : null);
  }

  @override
  Future<String> createSeries(RecurrenceSeriesEntity series) async {
    await _dao.insertSeries(RecurrenceMapper.toCompanion(series));
    return series.id;
  }

  @override
  Future<void> updateSeries(RecurrenceSeriesEntity series) {
    return _dao.updateSeries(RecurrenceMapper.toCompanion(series));
  }

  @override
  Future<void> deleteSeries(String ownerId, String id) {
    return _dao.deleteSeries(ownerId, id);
  }

  @override
  Future<List<RecurrenceExceptionEntity>> getExceptionsForSeries(String ownerId, String seriesId) {
    return _dao.getExceptionsForSeries(ownerId, seriesId)
        .then((list) => list.map(RecurrenceMapper.toExceptionEntity).toList());
  }

  @override
  Future<RecurrenceExceptionEntity?> getException(String ownerId, String seriesId, int occurrenceDate) {
    return _dao.getException(ownerId, seriesId, occurrenceDate)
        .then((e) => e != null ? RecurrenceMapper.toExceptionEntity(e) : null);
  }

  @override
  Future<String> createException(RecurrenceExceptionEntity exception) async {
    await _dao.insertException(
      RecurrenceMapper.exceptionToCompanion(exception),
    );
    return exception.id;
  }

  @override
  Future<void> updateException(RecurrenceExceptionEntity exception) {
    return _dao.updateException(RecurrenceMapper.exceptionToCompanion(exception));
  }

  @override
  Future<void> deleteException(String ownerId, String id) {
    return _dao.deleteException(ownerId, id);
  }

  @override
  Future<void> upsertException(RecurrenceExceptionEntity exception) {
    return _dao.upsertException(RecurrenceMapper.exceptionToCompanion(exception));
  }

  @override
  Future<bool> isOccurrenceDeleted(String ownerId, String seriesId, int occurrenceDate) {
    return _dao.isOccurrenceDeleted(ownerId, seriesId, occurrenceDate);
  }

  @override
  Future<RecurrenceExceptionEntity?> getOverrideForOccurrence(String ownerId, String seriesId, int occurrenceDate) {
    return _dao.getOverrideForOccurrence(ownerId, seriesId, occurrenceDate)
        .then((e) => e != null ? RecurrenceMapper.toExceptionEntity(e) : null);
  }
}