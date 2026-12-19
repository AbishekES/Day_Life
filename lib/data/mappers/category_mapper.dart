// lib/data/mappers/category_mapper.dart
// Category mapper

import 'package:drift/drift.dart';
import 'package:day_life/data/drift/database.dart';
import 'package:day_life/domain/entities/category.dart';

class CategoryMapper {
  static CategoryEntity toEntity(CategoriesData c) => CategoryEntity(
    id: c.id,
    ownerId: c.ownerId,
    name: c.name,
    color: c.color,
    icon: c.icon,
    isSystem: c.isSystem,
    sortOrder: c.sortOrder,
    createdAt: c.createdAt,
    updatedAt: c.updatedAt,
  );

  static CategoriesCompanion toCompanion(CategoryEntity entity) => CategoriesCompanion(
    id: Value(entity.id),
    ownerId: Value(entity.ownerId),
    name: Value(entity.name),
    color: Value(entity.color),
    icon: Value(entity.icon),
    isSystem: Value(entity.isSystem),
    sortOrder: Value(entity.sortOrder),
    createdAt: Value(entity.createdAt),
    updatedAt: Value(entity.updatedAt),
  );
}