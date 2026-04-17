import '../models/category_model.dart';
import '../services/database_service.dart';

class CategoryRepository {
  const CategoryRepository(this._databaseService);

  final DatabaseService _databaseService;

  Future<List<CategoryModel>> getAll() async {
    final db = await _databaseService.database;
    final result = await db.query(
      'categories',
      orderBy: 'name COLLATE NOCASE ASC',
    );

    return result.map(CategoryModel.fromMap).toList();
  }

  Future<CategoryModel> insert(CategoryModel category) async {
    final db = await _databaseService.database;
    final id = await db.insert('categories', category.toMap());

    return category.copyWith(id: id);
  }

  Future<void> update(CategoryModel category) async {
    final db = await _databaseService.database;
    await db.update(
      'categories',
      category.toMap(),
      where: 'id = ?',
      whereArgs: [category.id],
    );
  }
}
