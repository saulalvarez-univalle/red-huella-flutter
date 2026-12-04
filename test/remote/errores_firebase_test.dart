import 'dart:async';
import 'dart:io';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:red_huella/core/app_exception.dart';
import 'package:red_huella/data/remote/firebase_config.dart';

void main() {
  group('FirebaseConfig', () {
    test('usa por defecto el proyecto demo y puertos de emuladores', () {
      final opciones = FirebaseConfig.opciones();

      expect(opciones.projectId, 'demo-redhuella-flutter');
      expect(FirebaseConfig.hostEmulador, '10.0.2.2');
      expect(FirebaseConfig.puertoAuthEmulador, 9099);
      expect(FirebaseConfig.puertoFirestoreEmulador, 8085);
    });

    test('permite sobrescribir opciones de Firebase', () {
      final opciones = FirebaseConfig.opciones(
        apiKeyOverride: 'api-test',
        appIdOverride: 'app-test',
        messagingSenderIdOverride: 'sender-test',
        projectIdOverride: 'proyecto-test',
      );

      expect(opciones.apiKey, 'api-test');
      expect(opciones.appId, 'app-test');
      expect(opciones.messagingSenderId, 'sender-test');
      expect(opciones.projectId, 'proyecto-test');
      expect(opciones.authDomain, 'proyecto-test.firebaseapp.com');
    });
  });

  group('traducirErrorFirebase', () {
    test('mantiene intacta una AppException existente', () {
      const original = AppException('Mensaje propio');
      final resultado = traducirErrorFirebase(original);

      expect(identical(resultado, original), isTrue);
      expect(resultado.mensaje, 'Mensaje propio');
    });

    test('traduce credenciales incorrectas de FirebaseAuthException', () {
      for (final codigo in [
        'invalid-credential',
        'wrong-password',
        'user-not-found',
        'INVALID_LOGIN_CREDENTIALS',
      ]) {
        final error = FirebaseAuthException(code: codigo);
        final traducido = traducirErrorFirebase(error);

        expect(traducido.mensaje, 'Correo o contraseña incorrectos.');
        expect(traducido.causa, same(error));
      }
    });

    test('traduce correo ya registrado y otros códigos de Auth', () {
      expect(
        traducirErrorFirebase(
          FirebaseAuthException(code: 'email-already-in-use'),
        ).mensaje,
        'Ese correo electrónico ya está registrado.',
      );
      expect(
        traducirErrorFirebase(FirebaseAuthException(code: 'invalid-email'))
            .mensaje,
        'El correo electrónico no tiene un formato válido.',
      );
      expect(
        traducirErrorFirebase(FirebaseAuthException(code: 'weak-password'))
            .mensaje,
        contains('al menos 6 caracteres'),
      );
      expect(
        traducirErrorFirebase(FirebaseAuthException(code: 'user-disabled'))
            .mensaje,
        contains('suspendida'),
      );
      expect(
        traducirErrorFirebase(
          FirebaseAuthException(code: 'network-request-failed'),
        ).mensaje,
        contains('Sin conexión'),
      );
    });

    test('traduce códigos de Cloud Firestore (FirebaseException)', () {
      expect(
        traducirErrorFirebase(
          FirebaseException(
            plugin: 'cloud_firestore',
            code: 'permission-denied',
          ),
        ).mensaje,
        'No tienes permiso para realizar esta acción.',
      );
      expect(
        traducirErrorFirebase(
          FirebaseException(plugin: 'cloud_firestore', code: 'unavailable'),
        ).mensaje,
        contains('Sin conexión'),
      );
      expect(
        traducirErrorFirebase(
          FirebaseException(plugin: 'cloud_firestore', code: 'not-found'),
        ).mensaje,
        'No se encontró el registro solicitado.',
      );
      expect(
        traducirErrorFirebase(
          FirebaseException(plugin: 'cloud_firestore', code: 'unauthenticated'),
        ).mensaje,
        contains('sesión expiró'),
      );
    });

    test('traduce errores de red a mensaje sin conexión en español', () {
      for (final error in <Object>[
        const SocketException('Failed host lookup'),
        TimeoutException('Tiempo agotado'),
        http.ClientException('Connection closed'),
      ]) {
        final traducido = traducirErrorFirebase(error);

        expect(traducido.mensaje, contains('Sin conexión'));
        expect(traducido.causa, same(error));
      }
    });

    test('usa mensaje por defecto para errores desconocidos', () {
      final error = StateError('fallo interno');
      final traducido = traducirErrorFirebase(
        error,
        mensajePorDefecto: 'No se pudo completar la operación.',
      );

      expect(traducido.mensaje, 'No se pudo completar la operación.');
      expect(traducido.causa, same(error));
    });
  });
}
