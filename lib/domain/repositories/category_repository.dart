// lib/domain/repositories/category_repository.dart
// Category repository interface

import 'package:day_life/domain/entities/category.dart';

abstract class CategoryRepository {
  Stream<List<CategoryEntity>> watchAllCategories(String ownerId);
  Future<List<CategoryEntity>> getAllCategories(String ownerId);
  Future<CategoryEntity?> getCategory(String ownerId, String id);
  Future<String> createCategory(CategoryEntity category);
  Future<void> updateCategory(CategoryEntity category);
  Future<void> deleteCategory(String ownerId, String id);
  Future<bool> categoryNameExists(String ownerId, String name, {String? excludeId});
  Future<int> getCategoryCount(String ownerId);
}