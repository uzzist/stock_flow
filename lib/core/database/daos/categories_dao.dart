import 'package:drift/drift.dart';

import '../app_database.dart';
import '../tables/categories.dart';

part 'categories_dao.g.dart';

@DriftAccessor(tables: [Categories])
class CategoriesDao extends DatabaseAccessor<AppDatabase>
    with _$CategoriesDaoMixin {
  CategoriesDao(super.db);

  Stream<List<CategoryRow>> watchAll() =>
      (select(categories)..orderBy([(c) => OrderingTerm.asc(c.name)])).watch();

  Future<CategoryRow?> getBySlug(String slug) =>
      (select(categories)..where((c) => c.slug.equals(slug))).getSingleOrNull();

  Future<int> insertCategory(CategoriesCompanion entry) =>
      into(categories).insert(entry);

  /// Inserts the category, or renames the existing one with the same slug.
  /// Returns its local id.
  Future<int> upsertBySlug({required String slug, required String name}) async {
    final row = await into(categories).insertReturning(
      CategoriesCompanion.insert(slug: slug, name: name),
      onConflict: DoUpdate(
        (_) => CategoriesCompanion(
          name: Value(name),
          updatedAt: Value(DateTime.now().toUtc()),
        ),
        target: [categories.slug],
      ),
    );
    return row.id;
  }

  /// Returns whether a category with [id] existed.
  Future<bool> updateCategory(int id, CategoriesCompanion changes) async {
    final count = await (update(categories)..where((c) => c.id.equals(id)))
        .write(changes.copyWith(updatedAt: Value(DateTime.now().toUtc())));
    return count > 0;
  }

  /// Products in this category are kept and become uncategorized.
  Future<bool> deleteCategory(int id) async {
    final count = await (delete(
      categories,
    )..where((c) => c.id.equals(id))).go();
    return count > 0;
  }
}
