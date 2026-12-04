import '../../models/mascota.dart';

/// Mascotas en Firestore `mascotas`.
abstract class MascotaRepository {
  /// Disponibles y activas de refugios visibles (verificado y activo).
  /// Un solo `where()` en la consulta y el resto en memoria, como en la web,
  /// para no necesitar índices compuestos.
  Future<List<Mascota>> listarDisponibles();

  Future<Mascota> obtener(String id);

  /// Publica una mascota en el refugio del usuario con rol refugio.
  /// Devuelve el id del documento creado.
  Future<String> publicar({
    required String albergueId,
    required NuevaMascota datos,
  });
}
