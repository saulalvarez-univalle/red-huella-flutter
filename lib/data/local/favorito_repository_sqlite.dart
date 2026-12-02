import 'package:sqflite/sqflite.dart';

import '../../core/app_exception.dart';
import '../../models/favorito.dart';
import '../repositories/favorito_repository.dart';
import 'base_local.dart';

class SqliteFavoriteRepository implements FavoritoRepository {
  SqliteFavoriteRepository(this._local);

  final LocalDatabase _local;

  Future<T> _run<T>(Future<T> Function(Database) operation) async {
    try {
      return await operation(await _local.database);
    } on Exception catch (error) {
      throw AppException('No se pudo acceder a tus favoritos.', causa: error);
    }
  }

  @override
  Future<List<Favorito>> listar(String userId) => _run((db) async {
    final rows = await db.query(
      'favoritos',
      where: 'user_id = ?',
      whereArgs: [userId],
      orderBy: 'fecha_agregado DESC, mascota_id',
    );
    return rows.map(Favorito.fromRow).toList();
  });

  @override
  Future<bool> esFavorito(String userId, String mascotaId) => _run((db) async {
    final rows = await db.query(
      'favoritos',
      columns: ['mascota_id'],
      where: 'user_id = ? AND mascota_id = ?',
      whereArgs: [userId, mascotaId],
      limit: 1,
    );
    return rows.isNotEmpty;
  });

  @override
  Future<void> agregar(Favorito favorito) => _run((db) async {
    await db.insert(
      'favoritos',
      favorito.toRow(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  });

  @override
  Future<void> quitar(String userId, String mascotaId) => _run((db) async {
    await db.delete(
      'favoritos',
      where: 'user_id = ? AND mascota_id = ?',
      whereArgs: [userId, mascotaId],
    );
  });
}
