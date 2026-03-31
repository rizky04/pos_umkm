import '../../../../core/constants/database_constants.dart';
import '../../../../core/database/database_helper.dart';
import '../models/category_model.dart';
import '../models/product_model.dart';

class ProductRepository {
  final DatabaseHelper _databaseHelper = DatabaseHelper.instance;

  // ====================== CATEGORY CRUD ======================
  
  Future<List<CategoryModel>> getCategories() async {
    final db = await _databaseHelper.database;
    final List<Map<String, dynamic>> maps = await db.query(DatabaseConstants.tableCategories);
    return List.generate(maps.length, (i) {
      return CategoryModel.fromMap(maps[i]);
    });
  }

  Future<int> insertCategory(CategoryModel category) async {
    final db = await _databaseHelper.database;
    return await db.insert(DatabaseConstants.tableCategories, category.toMap());
  }

  Future<int> updateCategory(CategoryModel category) async {
    final db = await _databaseHelper.database;
    return await db.update(
      DatabaseConstants.tableCategories,
      category.toMap(),
      where: '${DatabaseConstants.colId} = ?',
      whereArgs: [category.id],
    );
  }

  Future<int> deleteCategory(int id) async {
    final db = await _databaseHelper.database;
    // Berkat constraint ON DELETE SET NULL, product dgn category ini akan jd null category_id nya, tidak terhapus
    return await db.delete(
      DatabaseConstants.tableCategories,
      where: '${DatabaseConstants.colId} = ?',
      whereArgs: [id],
    );
  }

  // ====================== PRODUCT CRUD ======================

  Future<List<ProductModel>> getProducts() async {
    final db = await _databaseHelper.database;
    final List<Map<String, dynamic>> maps = await db.query(DatabaseConstants.tableProducts);
    return List.generate(maps.length, (i) {
      return ProductModel.fromMap(maps[i]);
    });
  }

  Future<int> insertProduct(ProductModel product) async {
    final db = await _databaseHelper.database;
    return await db.insert(DatabaseConstants.tableProducts, product.toMap());
  }

  Future<int> updateProduct(ProductModel product) async {
    final db = await _databaseHelper.database;
    return await db.update(
      DatabaseConstants.tableProducts,
      product.toMap(),
      where: '${DatabaseConstants.colId} = ?',
      whereArgs: [product.id],
    );
  }

  Future<int> deleteProduct(int id) async {
    final db = await _databaseHelper.database;
    return await db.delete(
      DatabaseConstants.tableProducts,
      where: '${DatabaseConstants.colId} = ?',
      whereArgs: [id],
    );
  }

  Future<void> adjustStock(int productId, int quantityChange) async {
    final db = await _databaseHelper.database;
    await db.rawUpdate('''
      UPDATE ${DatabaseConstants.tableProducts}
      SET ${DatabaseConstants.colProductStock} = ${DatabaseConstants.colProductStock} + ?
      WHERE ${DatabaseConstants.colId} = ?
    ''', [quantityChange, productId]);
  }
}
