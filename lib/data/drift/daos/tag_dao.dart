// lib/data/drift/daos/tag_dao.dart
// Tag DAO

import 'package:drift/drift.dart';

import '../database.dart';
import '../tables/tags.dart';

part 'tag_dao.g.dart';

@DriftAccessor(tables: [Tags])
class TagDao extends DatabaseAccessor<AppDatabase> with _$TagDaoMixin {
  TagDao(super.db);

  // Watch all tags for an owner
  Stream<List<Tag>> watchAllTags(String ownerId) {
    return (select(tags)
          ..where((t) => t.ownerId.equals(ownerId))
          ..orderBy([(t) => OrderingTerm(expression: t.name)]))
        .watch();
  }

  // Get all tags for an owner
  Future<List<Tag>> getAllTags(String ownerId) {
    return (select(tags)
          ..where((t) => t.ownerId.equals(ownerId))
          ..orderBy([(t) => OrderingTerm(expression: t.name)]))
        .get();
  }

  // Get tag by ID
  Future<Tag?> getTag(String ownerId, String id) {
    return (select(tags)
          ..where((t) => t.ownerId.equals(ownerId) & t.id.equals(id)))
        .getSingleOrNull();
  }

  // Get tags by IDs
  Future<List<Tag>> getTagsByIds(String ownerId, List<String> ids) {
    if (ids.isEmpty) return Future.value([]);
    return (select(
      tags,
    )..where((t) => t.ownerId.equals(ownerId) & t.id.isIn(ids))).get();
  }

  // Insert tag
  Future<int> insertTag(TagsCompanion tag) {
    return into(tags).insert(tag);
  }

  // Update tag
  Future<bool> updateTag(TagsCompanion tag) async {
    final id = tag.id.value;
    final ownerId = tag.ownerId.value;
    final changed =
        await (update(tags)
              ..where((row) => row.id.equals(id) & row.ownerId.equals(ownerId)))
            .write(tag);
    return changed > 0;
  }

  // Delete tag
  Future<int> deleteTag(String ownerId, String id) {
    return (delete(
      tags,
    )..where((t) => t.ownerId.equals(ownerId) & t.id.equals(id))).go();
  }

  // Check if tag name exists for owner
  Future<bool> tagNameExists(String ownerId, String name, {String? excludeId}) {
    final query = select(tags)
      ..where((t) => t.ownerId.equals(ownerId) & t.name.equals(name));
    if (excludeId != null) {
      query.where((t) => t.id.isNotValue(excludeId));
    }
    return query.get().then((list) => list.isNotEmpty);
  }
}

// Type alias for convenience
typedef Tag = TagsData;
