import '../../models/mascota.dart';
import '../../models/solicitud_adopcion.dart';

/// Solicitudes en Firestore `solicitudes_adopcion`.
abstract class SolicitudRepository {
  /// Crea la solicitud `Pendiente` del adoptante actual.
  /// Lanza `AppException` si ya tiene una solicitud activa para esa mascota
  /// (Pendiente o Aprobada) o si la mascota no está disponible.
  Future<String> crear({
    required Mascota mascota,
    required DatosSolicitante datos,
  });

  /// Solicitudes del adoptante actual, más recientes primero.
  Future<List<SolicitudAdopcion>> misSolicitudes();
}
