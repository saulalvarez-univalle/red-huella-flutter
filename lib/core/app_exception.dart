/// Error de la app con un mensaje en español listo para mostrar al usuario.
///
/// Los repositorios traducen las excepciones de Firebase, sqflite, red o
/// Cloudinary a [AppException] para que los ViewModels no dependan de
/// ninguna librería concreta (RF de manejo de errores de la consigna).
class AppException implements Exception {
  const AppException(this.mensaje, {this.causa});

  final String mensaje;
  final Object? causa;

  @override
  String toString() => mensaje;
}

/// El adoptante ya tiene una solicitud Pendiente o Aprobada para la mascota.
///
/// Es un caso propio para que la pantalla ofrezca ir a "Mis solicitudes" en
/// lugar de dejar al usuario sin salida (revisión de UX de Estefania, RH-11).
class SolicitudDuplicadaException extends AppException {
  const SolicitudDuplicadaException()
    : super('Ya tienes una solicitud activa para esta mascota.');
}
