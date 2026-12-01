import 'package:pix_facil/data/datasource/app_database.dart';
import 'package:pix_facil/data/model/pix_profile_model.dart';
import 'package:sqflite/sqflite.dart';

/// Repositório local de perfis/chaves Pix (RF01–RF04).
class PixProfileRepository {
  PixProfileRepository(this._appDatabase);

  final AppDatabase _appDatabase;

  Future<List<PixProfileModel>> getAll() async {
    final Database db = await _appDatabase.database;
    final List<Map<String, dynamic>> rows = await db.query(
      AppDatabase.tablePixProfiles,
      orderBy: 'is_default DESC, created_at ASC',
    );
    return rows.map(PixProfileModel.fromJson).toList();
  }

  Future<PixProfileModel?> getById(String id) async {
    final Database db = await _appDatabase.database;
    final List<Map<String, dynamic>> rows = await db.query(
      AppDatabase.tablePixProfiles,
      where: 'id = ?',
      whereArgs: <Object>[id],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return PixProfileModel.fromJson(rows.first);
  }

  Future<PixProfileModel?> getDefault() async {
    final Database db = await _appDatabase.database;
    final List<Map<String, dynamic>> rows = await db.query(
      AppDatabase.tablePixProfiles,
      orderBy: 'is_default DESC, created_at ASC',
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return PixProfileModel.fromJson(rows.first);
  }

  Future<bool> hasAnyProfile() async {
    final Database db = await _appDatabase.database;
    final int? count = Sqflite.firstIntValue(
      await db.rawQuery(
        'SELECT COUNT(*) FROM ${AppDatabase.tablePixProfiles}',
      ),
    );
    return (count ?? 0) > 0;
  }

  /// Cria ou atualiza um perfil Pix garantindo que exista exatamente uma chave padrão.
  Future<PixProfileModel> save(PixProfileModel profile) async {
    final Database db = await _appDatabase.database;
    return db.transaction<PixProfileModel>((Transaction txn) async {
      final int existingCount = Sqflite.firstIntValue(
            await txn.rawQuery(
              'SELECT COUNT(*) FROM ${AppDatabase.tablePixProfiles}',
            ),
          ) ??
          0;

      final bool shouldBeDefault = profile.isDefault || existingCount == 0;
      if (shouldBeDefault) {
        await txn.update(
          AppDatabase.tablePixProfiles,
          <String, Object?>{'is_default': 0},
        );
      }

      final PixProfileModel toSave = profile.copyWith(isDefault: shouldBeDefault);
      await txn.insert(
        AppDatabase.tablePixProfiles,
        toSave.toJson(),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );

      // Garante que pelo menos um perfil permaneça padrão caso o único padrão tenha sido desmarcado.
      final int defaultCount = Sqflite.firstIntValue(
            await txn.rawQuery(
              'SELECT COUNT(*) FROM ${AppDatabase.tablePixProfiles} WHERE is_default = 1',
            ),
          ) ??
          0;
      if (defaultCount == 0) {
        await txn.update(
          AppDatabase.tablePixProfiles,
          <String, Object?>{'is_default': 1},
          where: 'id = ?',
          whereArgs: <Object>[toSave.id],
        );
        return toSave.copyWith(isDefault: true);
      }

      return toSave;
    });
  }

  Future<void> setDefault(String id) async {
    final Database db = await _appDatabase.database;
    await db.transaction((Transaction txn) async {
      await txn.update(
        AppDatabase.tablePixProfiles,
        <String, Object?>{'is_default': 0},
      );
      await txn.update(
        AppDatabase.tablePixProfiles,
        <String, Object?>{'is_default': 1},
        where: 'id = ?',
        whereArgs: <Object>[id],
      );
    });
  }

  Future<void> delete(String id) async {
    final Database db = await _appDatabase.database;
    await db.transaction((Transaction txn) async {
      await txn.delete(
        AppDatabase.tablePixProfiles,
        where: 'id = ?',
        whereArgs: <Object>[id],
      );

      final int defaultCount = Sqflite.firstIntValue(
            await txn.rawQuery(
              'SELECT COUNT(*) FROM ${AppDatabase.tablePixProfiles} WHERE is_default = 1',
            ),
          ) ??
          0;
      if (defaultCount == 0) {
        final List<Map<String, dynamic>> remaining = await txn.query(
          AppDatabase.tablePixProfiles,
          orderBy: 'created_at ASC',
          limit: 1,
        );
        if (remaining.isNotEmpty) {
          await txn.update(
            AppDatabase.tablePixProfiles,
            <String, Object?>{'is_default': 1},
            where: 'id = ?',
            whereArgs: <Object>[remaining.first['id']],
          );
        }
      }
    });
  }
}
