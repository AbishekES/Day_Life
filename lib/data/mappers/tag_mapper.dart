// lib/data/mappers/tag_mapper.dart
// Tag mapper

import 'package:drift/drift.dart';
import 'package:day_life/data/drift/database.dart';
import 'package:day_life/domain/entities/tag.dart';

class TagMapper {
  static TagEntity toEntity(TagsData t) => TagEntity(
    id: t.id,
    ownerId: t.ownerId,
    name: t.name,
    color: t.color,
    createdAt: t.createdAt,
    updatedAt: t.updatedAt,
  );

  static TagsCompanion toCompanion(TagEntity entity) => TagsCompanion(
    id: Value(entity.id),
    ownerId: Value(entity.ownerId),
    name: Value(entity.name),
    color: Value(entity.color),
    createdAt: Value(entity.createdAt),
    updatedAt: Value(entity.updatedAt),
  );
}