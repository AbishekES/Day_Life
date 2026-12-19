// lib/domain/repositories/tag_repository.dart
// Tag repository interface

import 'package:day_life/domain/entities/tag.dart';

abstract class TagRepository {
  Stream<List<TagEntity>> watchAllTags(String ownerId);
  Future<List<TagEntity>> getAllTags(String ownerId);
  Future<TagEntity?> getTag(String ownerId, String id);
  Future<List<TagEntity>> getTagsByIds(String ownerId, List<String> ids);
  Future<String> createTag(TagEntity tag);
  Future<void> updateTag(TagEntity tag);
  Future<void> deleteTag(String ownerId, String id);
  Future<bool> tagNameExists(String ownerId, String name, {String? excludeId});
}