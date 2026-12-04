import 'dart:async';
import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../../core/app_exception.dart';

/// Configuración e inicialización de Firebase para Red Huella.
///
/// Lee las opciones desde `--dart-define` y usa por defecto los valores del
/// proyecto de demostración local (`demo-redhuella-flutter`) para trabajar con
/// los emuladores sin tocar ningún proyecto real de Firebase.
class FirebaseConfig {
  const FirebaseConfig._();

  static const String apiKey = String.fromEnvironment(
    'FIREBASE_API_KEY',
    defaultValue: 'demo-redhuella-api-key',
  );

  static const String appId = String.fromEnvironment(
    'FIREBASE_APP_ID',
    defaultValue: '1:000000000000:android:0000000000000000000000',
  );

  static const String messagingSenderId = String.fromEnvironment(
    'FIREBASE_SENDER_ID',
    defaultValue: '000000000000',
  );

  static const String projectId = String.fromEnvironment(
    'FIREBASE_PROJECT_ID',
    defaultValue: 'demo-redhuella-flutter',
  );

  static const bool usarEmuladores = bool.fromEnvironment(
    'USAR_EMULADORES',
    defaultValue: false,
  );

  /// En el emulador de Android, `10.0.2.2` apunta al `localhost` del equipo.
  static const String hostEmulador = String.fromEnvironment(
    'EMULADOR_HOST',
    defaultValue: '10.0.2.2',
  );

  static const int puertoAuthEmulador = 9099;
  static const int puertoFirestoreEmulador = 8085;

  /// Construye las [FirebaseOptions] activas (o sobrescritas en pruebas).
  static FirebaseOptions opciones({
    String? apiKeyOverride,
    String? appIdOverride,
    String? messagingSenderIdOverride,
    String? projectIdOverride,
  }) {
    final proyecto = projectIdOverride ?? projectId;
    return FirebaseOptions(
      apiKey: apiKeyOverride ?? apiKey,
      appId: appIdOverride ?? appId,
      messagingSenderId: messagingSenderIdOverride ?? messagingSenderId,
      projectId: proyecto,
      authDomain: '$proyecto.firebaseapp.com',
      storageBucket: '$proyecto.firebasestorage.app',
    );
  }

  /// Inicializa Firebase y, cuando [conEmuladores] es `true` (o se compiló con
  /// `--dart-define=USAR_EMULADORES=true`), conecta Auth (9099) y Firestore
  /// (8085) a [host] (`10.0.2.2` por defecto).
  static Future<FirebaseApp> inicializar({
    bool? conEmuladores,
    String? host,
  }) async {
    try {
      final app = Firebase.apps.isEmpty
          ? await Firebase.initializeApp(options: opciones())
          : Firebase.app();

      final activarEmuladores = conEmuladores ?? usarEmuladores;
      if (activarEmuladores) {
        final direccion = host ?? hostEmulador;
        await FirebaseAuth.instance.useAuthEmulator(
          direccion,
          puertoAuthEmulador,
        );
        FirebaseFirestore.instance.useFirestoreEmulator(
          direccion,
          puertoFirestoreEmulador,
        );
      }

      return app;
    } catch (error) {
      throw traducirErrorFirebase(
        error,
        mensajePorDefecto: 'No se pudo inicializar la conexión con Firebase.',
      );
    }
  }
}

/// Traduce excepciones de Firebase Auth, Cloud Firestore y red a [AppException]
/// con mensajes claros en español para mostrar al usuario.
AppException traducirErrorFirebase(
  Object error, {
  String mensajePorDefecto = 'Ocurrió un error inesperado. Intenta nuevamente.',
}) {
  if (error is AppException) {
    return error;
  }

  if (error is FirebaseAuthException) {
    // En Android, el emulador de Auth a veces devuelve el motivo solo en el
    // mensaje (p. ej. INVALID_PASSWORD) con un código genérico.
    final detalle = (error.message ?? '').toUpperCase();
    final credencialInvalida = const [
      'INVALID_PASSWORD',
      'INVALID_LOGIN_CREDENTIALS',
      'EMAIL_NOT_FOUND',
    ].any(detalle.contains);
    final codigo = credencialInvalida
        ? 'invalid-credential'
        : error.code.toLowerCase();
    if (kDebugMode) {
      debugPrint('FirebaseAuthException ${error.code}: ${error.message}');
    }
    final mensaje = switch (codigo) {
      'invalid-credential' ||
      'wrong-password' ||
      'user-not-found' ||
      'invalid-login-credentials' ||
      'invalid_login_credentials' => 'Correo o contraseña incorrectos.',
      'invalid-email' => 'El correo electrónico no tiene un formato válido.',
      'email-already-in-use' => 'Ese correo electrónico ya está registrado.',
      'weak-password' =>
        'La contraseña es demasiado débil. Usa al menos 6 caracteres.',
      'user-disabled' =>
        'Tu cuenta fue suspendida. Contacta con la administración.',
      'too-many-requests' =>
        'Demasiados intentos seguidos. Espera unos minutos e intenta de nuevo.',
      'network-request-failed' =>
        'Sin conexión a internet. Revisa tu red e intenta de nuevo.',
      'operation-not-allowed' =>
        'Este método de inicio de sesión no está habilitado.',
      'requires-recent-login' =>
        'Por seguridad, vuelve a iniciar sesión e intenta de nuevo.',
      _ => 'No se pudo completar la autenticación. Intenta de nuevo.',
    };
    return AppException(mensaje, causa: error);
  }

  if (error is FirebaseException) {
    final codigo = error.code.toLowerCase();
    final mensaje = switch (codigo) {
      'permission-denied' => 'No tienes permiso para realizar esta acción.',
      'unavailable' || 'deadline-exceeded' =>
        'Sin conexión con el servidor. Revisa tu red e intenta de nuevo.',
      'not-found' => 'No se encontró el registro solicitado.',
      'already-exists' => 'El registro ya existe.',
      'unauthenticated' => 'Tu sesión expiró. Inicia sesión nuevamente.',
      'invalid-argument' || 'failed-precondition' =>
        'Los datos enviados no son válidos para esta operación.',
      'cancelled' => 'La operación fue cancelada.',
      'resource-exhausted' => 'El servicio está temporalmente ocupado. Intenta de nuevo en unos minutos.',
      _ => 'Ocurrió un error al comunicarse con el servidor. Intenta de nuevo.',
    };
    return AppException(mensaje, causa: error);
  }

  if (error is SocketException ||
      error is TimeoutException ||
      error is http.ClientException) {
    return AppException(
      'Sin conexión a internet. Revisa tu red e intenta de nuevo.',
      causa: error,
    );
  }

  return AppException(mensajePorDefecto, causa: error);
}
