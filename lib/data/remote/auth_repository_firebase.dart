import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../core/app_exception.dart';
import '../../models/usuario.dart';
import '../repositories/auth_repository.dart';
import 'firebase_config.dart';

/// Implementación de [AuthRepository] con Firebase Authentication y el perfil
/// guardado en Firestore (`users/{uid}`).
class AuthRepositoryFirebase implements AuthRepository {
  AuthRepositoryFirebase({FirebaseAuth? auth, FirebaseFirestore? firestore})
    : _auth = auth ?? FirebaseAuth.instance,
      _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseAuth _auth;
  final FirebaseFirestore _firestore;
  Usuario? _usuarioActual;

  CollectionReference<Map<String, dynamic>> get _usuarios =>
      _firestore.collection('users');

  @override
  Usuario? get usuarioActual => _usuarioActual;

  @override
  Stream<Usuario?> cambiosDeSesion() {
    return _auth.authStateChanges().asyncMap((firebaseUser) async {
      if (firebaseUser == null) {
        _usuarioActual = null;
        return null;
      }

      try {
        final perfil = await _cargarPerfil(firebaseUser);
        _usuarioActual = perfil;
        return perfil;
      } on AppException {
        rethrow;
      } catch (error) {
        if (_usuarioActual?.uid == firebaseUser.uid) {
          return _usuarioActual;
        }
        final respaldo = _usuarioRespaldo(firebaseUser);
        _usuarioActual = respaldo;
        return respaldo;
      }
    });
  }

  @override
  Future<Usuario> iniciarSesion({
    required String email,
    required String password,
  }) async {
    try {
      final credencial = await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      final firebaseUser = credencial.user;
      if (firebaseUser == null) {
        throw const AppException(
          'No se pudo iniciar sesión. Intenta nuevamente.',
        );
      }

      final usuario = await _cargarPerfil(firebaseUser);
      _usuarioActual = usuario;
      return usuario;
    } catch (error) {
      throw traducirErrorFirebase(
        error,
        mensajePorDefecto: 'No se pudo iniciar sesión. Intenta nuevamente.',
      );
    }
  }

  @override
  Future<Usuario> registrarAdoptante({
    required String nombreCompleto,
    required String email,
    required String password,
  }) async {
    final nombreLimpio = nombreCompleto.trim();
    final correoLimpio = email.trim();
    User? usuarioCreado;

    try {
      final credencial = await _auth.createUserWithEmailAndPassword(
        email: correoLimpio,
        password: password,
      );
      usuarioCreado = credencial.user;
      if (usuarioCreado == null) {
        throw const AppException(
          'No se pudo crear la cuenta. Intenta nuevamente.',
        );
      }

      final uid = usuarioCreado.uid;
      await _usuarios.doc(uid).set({
        'uid': uid,
        'nombreCompleto': nombreLimpio,
        'email': correoLimpio,
        'rol': Usuario.rolAdoptante,
        'estadoCuenta': 'Activo',
        'fechaRegistro': FieldValue.serverTimestamp(),
      });

      await usuarioCreado.updateDisplayName(nombreLimpio);

      final usuario = Usuario(
        uid: uid,
        nombreCompleto: nombreLimpio,
        email: correoLimpio,
        rol: Usuario.rolAdoptante,
      );
      _usuarioActual = usuario;
      return usuario;
    } catch (error) {
      if (usuarioCreado != null) {
        try {
          await usuarioCreado.delete();
        } catch (_) {
          // Si falla la limpieza, se prioriza informar el error original.
        }
      }
      throw traducirErrorFirebase(
        error,
        mensajePorDefecto: 'No se pudo completar el registro.',
      );
    }
  }

  @override
  Future<void> enviarRecuperacion(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email.trim());
    } catch (error) {
      throw traducirErrorFirebase(
        error,
        mensajePorDefecto: 'No se pudo enviar el correo de recuperación.',
      );
    }
  }

  @override
  Future<void> cerrarSesion() async {
    try {
      await _auth.signOut();
      _usuarioActual = null;
    } catch (error) {
      throw traducirErrorFirebase(
        error,
        mensajePorDefecto: 'No se pudo cerrar la sesión.',
      );
    }
  }

  Future<Usuario> _cargarPerfil(User firebaseUser) async {
    final doc = await _usuarios.doc(firebaseUser.uid).get();
    final data = doc.data();
    if (!doc.exists || data == null) {
      return _usuarioRespaldo(firebaseUser);
    }

    final estadoCuenta = (data['estadoCuenta'] ?? 'Activo') as String;
    if (estadoCuenta == 'Suspendido') {
      await _auth.signOut();
      _usuarioActual = null;
      throw const AppException(
        'Tu cuenta fue suspendida. Contacta con la administración.',
      );
    }

    return Usuario.fromMap(firebaseUser.uid, data);
  }

  Usuario _usuarioRespaldo(User firebaseUser) => Usuario(
    uid: firebaseUser.uid,
    nombreCompleto: firebaseUser.displayName ?? '',
    email: firebaseUser.email ?? '',
    rol: Usuario.rolAdoptante,
  );
}
