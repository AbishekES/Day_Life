// lib/data/repositories/tag_repository_impl.dart
// Tag repository implementation

import 'package:day_life/data/drift/daos/tag_dao.dart';
import 'package:day_life/data/mappers/tag_mapper.dart';
import 'package:day_life/domain/entities/tag.dart';
import 'package:day_life/domain/repositories/tag_repository.dart';

class TagRepositoryImpl implements TagRepository {
  final TagDao _dao;

  TagRepositoryImpl(this._dao);

  @override
  Stream<List<TagEntity>> watchAllTags(String ownerId) {
    return _dao.watchAllTags(ownerId).map((list) => list.map(TagMapper.toEntity).toList());
  }

  @override
  Future<List<TagEntity>> getAllTags(String ownerId) {
    return _dao.getAllTags(ownerId).then((list) => list.map(TagMapper.toEntity).toList());
  }

  @override
  Future<TagEntity?> getTag(String ownerId, String id) {
    return _dao.getTag(ownerId, id).then((t) => t != null ? TagMapper.toEntity(t) : null);
  }

  @override
  Future<List<TagEntity>> getTagsByIds(String ownerId, List<String> ids) {
    return _dao.getTagsByIds(ownerId, ids).then((list) => list.map(TagMapper.toEntity).toList());
  }

  @override
  Future<String> createTag(TagEntity tag) async {
    await _dao.insertTag(TagMapper.toCompanion(tag));
    return tag.id;
  }

  @override
  Future<void> updateTag(TagEntity tag) {
    return _dao.updateTag(TagMapper.toCompanion(tag));
  }

  @override
  Future<void> deleteTag(String ownerId, String id) {
    return _dao.deleteTag(ownerId, id);
  }

  @override
  Future<bool> tagNameExists(String ownerId, String name, {String? excludeId}) {
    return _dao.tagNameExists(ownerId, name, excludeId: excludeId);
  }
}