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
