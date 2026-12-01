import 'package:pix_facil/data/datasource/app_database.dart';
import 'package:pix_facil/data/model/product_model.dart';
import 'package:sqflite/sqflite.dart';

/// Repositório local de produtos com preços em centavos (RF05–RF07).
class ProductRepository {
  ProductRepository(this._appDatabase);

  final AppDatabase _appDatabase;

  Future<List<ProductModel>> getAll({bool onlyActive = false}) async {
    final Database db = await _appDatabase.database;
    final List<Map<String, dynamic>> rows = await db.query(
      AppDatabase.tableProducts,
      where: onlyActive ? 'is_active = 1' : null,
      orderBy: 'is_active DESC, name COLLATE NOCASE ASC',
    );
    return rows.map(ProductModel.fromJson).toList();
  }

  Future<ProductModel?> getById(String id) async {
    final Database db = await _appDatabase.database;
    final List<Map<String, dynamic>> rows = await db.query(
      AppDatabase.tableProducts,
      where: 'id = ?',
      whereArgs: <Object>[id],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return ProductModel.fromJson(rows.first);
  }

  Future<void> save(ProductModel product) async {
    final Database db = await _appDatabase.database;
    await db.insert(
      AppDatabase.tableProducts,
      product.toJson(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> setActive(String id, bool isActive) async {
    final Database db = await _appDatabase.database;
    await db.update(
      AppDatabase.tableProducts,
      <String, Object?>{'is_active': isActive ? 1 : 0},
      where: 'id = ?',
      whereArgs: <Object>[id],
    );
  }

  /// Exclui o produto do catálogo sem afetar cobranças históricas (Regra #5).
  Future<void> delete(String id) async {
    final Database db = await _appDatabase.database;
    await db.delete(
      AppDatabase.tableProducts,
      where: 'id = ?',
      whereArgs: <Object>[id],
    );
  }
}
