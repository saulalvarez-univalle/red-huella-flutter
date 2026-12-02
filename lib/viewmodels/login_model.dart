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
}
