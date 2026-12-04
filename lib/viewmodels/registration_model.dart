import '../data/repositories/auth_repository.dart';
import '../models/usuario.dart';
import 'screen_model.dart';

class RegistrationModel extends ScreenModel {
  RegistrationModel(this._auth);

  final AuthRepository _auth;
  Usuario? user;

  Future<bool> submit(String name, String email, String password) =>
      run(() async {
        user = await _auth.registrarAdoptante(
          nombreCompleto: name,
          email: email,
          password: password,
        );
      });
}
