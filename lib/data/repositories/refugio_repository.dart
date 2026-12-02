import '../../models/refugio.dart';

/// Refugios en Firestore `albergues`.
abstract class RefugioRepository {
  Future<Refugio> obtener(String id);

  /// Refugio del usuario con rol `Albergue/Refugio`, o `null` si no tiene.
  Future<Refugio?> delUsuario(String userId);
}
