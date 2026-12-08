import '../data/repositories/auth_repository.dart';
import '../models/usuario.dart';
import 'screen_model.dart';

class LoginModel extends ScreenModel {
  LoginModel(this._auth);

  final AuthRepository _auth;
  Usuario? user;

  Future<bool> submit(String email, String password) => run(() async {
    user = await _auth.iniciarSesion(email: email, password: password);
  });

  /// Pide a Firebase el correo para restablecer la contraseña. Responde lo
  /// mismo exista o no la cuenta, como hace Firebase, para no revelar qué
  /// correos están registrados.
  Future<bool> resetPassword(String email) =>
      run(() => _auth.enviarRecuperacion(email));
}
