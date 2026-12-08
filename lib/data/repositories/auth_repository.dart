import '../../models/usuario.dart';

/// Sesión con Firebase Authentication (implementación en `data/remote/`).
///
/// Todos los métodos lanzan `AppException` con un mensaje en español.
abstract class AuthRepository {
  /// Emite el usuario con su perfil de `users` o `null` sin sesión.
  Stream<Usuario?> cambiosDeSesion();

  Usuario? get usuarioActual;

  Future<Usuario> iniciarSesion({
    required String email,
    required String password,
  });

  /// Crea la cuenta y el documento `users/{uid}` con rol `Adoptante`.
  Future<Usuario> registrarAdoptante({
    required String nombreCompleto,
    required String email,
    required String password,
  });

  /// Envía el correo de Firebase para restablecer la contraseña.
  Future<void> enviarRecuperacion(String email);

  Future<void> cerrarSesion();
}
