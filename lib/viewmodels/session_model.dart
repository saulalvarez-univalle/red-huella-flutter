import 'dart:async';

import '../core/app_exception.dart';
import '../data/repositories/auth_repository.dart';
import '../models/usuario.dart';
import 'screen_model.dart';

class SessionModel extends ScreenModel {
  SessionModel(this._auth) : user = _auth.usuarioActual {
    _subscription = _auth.cambiosDeSesion().listen(
      (value) {
        user = value;
        error = null;
        notifyListeners();
      },
      onError: (Object failure) {
        user = null;
        error = failure is AppException
            ? failure.mensaje
            : 'No se pudo comprobar tu sesión.';
        notifyListeners();
      },
    );
  }

  final AuthRepository _auth;
  late final StreamSubscription<Usuario?> _subscription;
  Usuario? user;

  Future<bool> signOut() => run(_auth.cerrarSesion);

  @override
  void dispose() {
    unawaited(_subscription.cancel());
    super.dispose();
  }
}
