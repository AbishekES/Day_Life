// lib/data/repositories/category_repository_impl.dart
// Category repository implementation

import 'package:day_life/data/drift/daos/category_dao.dart';
import 'package:day_life/data/mappers/category_mapper.dart';
import 'package:day_life/domain/entities/category.dart';
import 'package:day_life/domain/repositories/category_repository.dart';

class CategoryRepositoryImpl implements CategoryRepository {
  final CategoryDao _dao;

  CategoryRepositoryImpl(this._dao);

  @override
  Stream<List<CategoryEntity>> watchAllCategories(String ownerId) {
    return _dao.watchAllCategories(ownerId).map((list) => list.map(CategoryMapper.toEntity).toList());
  }

  @override
  Future<List<CategoryEntity>> getAllCategories(String ownerId) {
    return _dao.getAllCategories(ownerId).then((list) => list.map(CategoryMapper.toEntity).toList());
  }

  @override
  Future<CategoryEntity?> getCategory(String ownerId, String id) {
    return _dao.getCategory(ownerId, id).then((c) => c != null ? CategoryMapper.toEntity(c) : null);
  }

  @override
  Future<String> createCategory(CategoryEntity category) async {
    await _dao.insertCategory(CategoryMapper.toCompanion(category));
    return category.id;
  }

  @override
  Future<void> updateCategory(CategoryEntity category) {
    return _dao.updateCategory(CategoryMapper.toCompanion(category));
  }

  @override
  Future<void> deleteCategory(String ownerId, String id) {
    return _dao.deleteCategory(ownerId, id);
  }

  @override
  Future<bool> categoryNameExists(String ownerId, String name, {String? excludeId}) {
    return _dao.categoryNameExists(ownerId, name, excludeId: excludeId);
  }

  @override
  Future<int> getCategoryCount(String ownerId) {
    return _dao.getCategoryCount(ownerId);
  }
}