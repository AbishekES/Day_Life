// lib/data/drift/daos/category_dao.dart
// Category DAO

import 'package:drift/drift.dart';

import '../database.dart';
import '../tables/categories.dart';

part 'category_dao.g.dart';

@DriftAccessor(tables: [Categories])
class CategoryDao extends DatabaseAccessor<AppDatabase>
    with _$CategoryDaoMixin {
  CategoryDao(super.db);

  // Watch all categories for an owner
  Stream<List<Category>> watchAllCategories(String ownerId) {
    return (select(categories)
          ..where((c) => c.ownerId.equals(ownerId))
          ..orderBy([
            (c) => OrderingTerm(expression: c.sortOrder),
            (c) => OrderingTerm(expression: c.name),
          ]))
        .watch();
  }

  // Get all categories for an owner
  Future<List<Category>> getAllCategories(String ownerId) {
    return (select(categories)
          ..where((c) => c.ownerId.equals(ownerId))
          ..orderBy([
            (c) => OrderingTerm(expression: c.sortOrder),
            (c) => OrderingTerm(expression: c.name),
          ]))
        .get();
  }

  // Get category by ID
  Future<Category?> getCategory(String ownerId, String id) {
    return (select(categories)
          ..where((c) => c.ownerId.equals(ownerId) & c.id.equals(id)))
        .getSingleOrNull();
  }

  // Insert category
  Future<int> insertCategory(CategoriesCompanion category) {
    return into(categories).insert(category);
  }

  // Update category
  Future<bool> updateCategory(CategoriesCompanion category) async {
    final id = category.id.value;
    final ownerId = category.ownerId.value;
    final changed =
        await (update(categories)
              ..where((row) => row.id.equals(id) & row.ownerId.equals(ownerId)))
            .write(category);
    return changed > 0;
  }

  // Delete category
  Future<int> deleteCategory(String ownerId, String id) {
    return (delete(
      categories,
    )..where((c) => c.ownerId.equals(ownerId) & c.id.equals(id))).go();
  }

  // Check if category name exists for owner
  Future<bool> categoryNameExists(
    String ownerId,
    String name, {
    String? excludeId,
  }) {
    final query = select(categories)
      ..where((c) => c.ownerId.equals(ownerId) & c.name.equals(name));
    if (excludeId != null) {
      query.where((c) => c.id.isNotValue(excludeId));
    }
    return query.get().then((list) => list.isNotEmpty);
  }

  // Get category count for owner
  Future<int> getCategoryCount(String ownerId) {
    return customSelect(
      'SELECT COUNT(*) as count FROM categories WHERE owner_id = ?',
      variables: [Variable<String>(ownerId)],
    ).map((row) => row.read<int>('count')).getSingle();
  }
}

// Type alias for convenience
typedef Category = CategoriesData;
