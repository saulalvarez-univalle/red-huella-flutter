import '../../models/favorito.dart';

/// Favoritos en SQLite (tabla `favoritos`), separados por usuario.
abstract class FavoritoRepository {
  Future<List<Favorito>> listar(String userId);
  Future<bool> esFavorito(String userId, String mascotaId);
  Future<void> agregar(Favorito favorito);
  Future<void> quitar(String userId, String mascotaId);
}
