import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:path/path.dart' as p;
import 'package:red_huella/core/app_exception.dart';
import 'package:red_huella/data/remote/imagen_repository_cloudinary.dart';

class _ClienteHttpFalso extends http.BaseClient {
  _ClienteHttpFalso(this._manejador);

  final Future<http.StreamedResponse> Function(http.BaseRequest request)
  _manejador;

  http.BaseRequest? ultimaPeticion;

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    ultimaPeticion = request;
    // Consume el flujo para ejercitar el reporte de progreso sin red.
    await request.finalize().toBytes();
    return _manejador(request);
  }
}

void main() {
  late Directory dirTemporal;
  late File archivoValido;

  setUp(() async {
    dirTemporal = await Directory.systemTemp.createTemp('red_huella_cloud_');
    archivoValido = File(p.join(dirTemporal.path, 'mascota.jpg'));
    await archivoValido.writeAsBytes(List<int>.filled(256, 42));
  });

  tearDown(() async {
    if (await dirTemporal.exists()) {
      await dirTemporal.delete(recursive: true);
    }
  });

  group('ImagenRepositoryCloudinary - armado de petición', () {
    test(
      'arma MultipartRequest unsigned con cloud, preset, carpeta y archivo',
      () async {
        final repo = ImagenRepositoryCloudinary(
          cloudName: 'nube-prueba',
          uploadPreset: 'preset_prueba',
        );
        final peticion = await repo.construirPeticion(archivoValido.path);

        expect(peticion.method, 'POST');
        expect(
          peticion.url.toString(),
          'https://api.cloudinary.com/v1_1/nube-prueba/image/upload',
        );
        expect(peticion.fields['upload_preset'], 'preset_prueba');
        expect(peticion.fields['folder'], 'redhuella-flutter-demo');
        expect(peticion.fields.containsKey('api_secret'), isFalse);
        expect(peticion.fields.containsKey('api_key'), isFalse);
        expect(peticion.url.queryParameters, isEmpty);

        expect(peticion.files, hasLength(1));
        expect(peticion.files.first.field, 'file');
        expect(peticion.files.first.filename, 'mascota.jpg');
        expect(peticion.files.first.length, 256);
      },
    );

    test('permite personalizar cloudName y uploadPreset', () async {
      final repo = ImagenRepositoryCloudinary(
        cloudName: 'mi-nube',
        uploadPreset: 'mi_preset',
      );
      final peticion = await repo.construirPeticion(archivoValido.path);

      expect(
        peticion.url.toString(),
        'https://api.cloudinary.com/v1_1/mi-nube/image/upload',
      );
      expect(peticion.fields['upload_preset'], 'mi_preset');
      expect(peticion.fields['folder'], 'redhuella-flutter-demo');
    });
  });

  group('ImagenRepositoryCloudinary - subida sin red', () {
    test('devuelve secure_url y reporta progreso ante respuesta 200', () async {
      const urlEsperada =
          'https://res.cloudinary.com/nube-prueba/image/upload/v1/redhuella-flutter-demo/luna.jpg';
      final cliente = _ClienteHttpFalso((_) async {
        final cuerpo = jsonEncode({'secure_url': urlEsperada});
        return http.StreamedResponse(
          Stream.value(utf8.encode(cuerpo)),
          200,
          headers: {'content-type': 'application/json'},
        );
      });

      final repo = ImagenRepositoryCloudinary(
        cliente: cliente,
        cloudName: 'nube-prueba',
        uploadPreset: 'preset_prueba',
      );
      final progresos = <double>[];

      final resultado = await repo.subir(
        archivoValido.path,
        alProgresar: progresos.add,
      );

      expect(resultado, urlEsperada);
      expect(cliente.ultimaPeticion, isA<http.MultipartRequest>());
      expect(progresos, isNotEmpty);
      expect(progresos.first, 0.0);
      expect(progresos.last, 1.0);
    });

    test('propaga mensaje de error JSON devuelto por Cloudinary', () async {
      final cliente = _ClienteHttpFalso((_) async {
        final cuerpo = jsonEncode({
          'error': {'message': 'Upload preset not found'},
        });
        return http.StreamedResponse(Stream.value(utf8.encode(cuerpo)), 400);
      });

      final repo = ImagenRepositoryCloudinary(
        cliente: cliente,
        cloudName: 'nube-prueba',
        uploadPreset: 'preset_prueba',
      );

      expect(
        () => repo.subir(archivoValido.path),
        throwsA(
          isA<AppException>().having(
            (e) => e.mensaje,
            'mensaje',
            contains('Upload preset not found'),
          ),
        ),
      );
    });

    test('lanza AppException si Cloudinary no devuelve secure_url', () async {
      final cliente = _ClienteHttpFalso((_) async {
        return http.StreamedResponse(
          Stream.value(utf8.encode(jsonEncode({'public_id': 'sin_url'}))),
          200,
        );
      });

      final repo = ImagenRepositoryCloudinary(
        cliente: cliente,
        cloudName: 'nube-prueba',
        uploadPreset: 'preset_prueba',
      );

      expect(
        () => repo.subir(archivoValido.path),
        throwsA(
          isA<AppException>().having(
            (e) => e.mensaje,
            'mensaje',
            contains('no devolvió la dirección'),
          ),
        ),
      );
    });

    test('traduce errores de red a AppException en español', () async {
      final cliente = _ClienteHttpFalso((_) async {
        throw const SocketException('Sin red');
      });

      final repo = ImagenRepositoryCloudinary(
        cliente: cliente,
        cloudName: 'nube-prueba',
        uploadPreset: 'preset_prueba',
      );

      expect(
        () => repo.subir(archivoValido.path),
        throwsA(
          isA<AppException>().having(
            (e) => e.mensaje,
            'mensaje',
            contains('Sin conexión'),
          ),
        ),
      );
    });

    test(
      'valida archivo inexistente, extensión no permitida y configuración',
      () async {
        final repo = ImagenRepositoryCloudinary(
          cloudName: 'nube-prueba',
          uploadPreset: 'preset_prueba',
        );

        await expectLater(
          repo.subir(p.join(dirTemporal.path, 'no_existe.jpg')),
          throwsA(
            isA<AppException>().having(
              (e) => e.mensaje,
              'mensaje',
              contains('No se encontró'),
            ),
          ),
        );

        final archivoPdf = File(p.join(dirTemporal.path, 'documento.pdf'));
        await archivoPdf.writeAsBytes([1, 2, 3]);
        await expectLater(
          repo.subir(archivoPdf.path),
          throwsA(
            isA<AppException>().having(
              (e) => e.mensaje,
              'mensaje',
              contains('JPG, PNG o WEBP'),
            ),
          ),
        );

        final repoSinConfig = ImagenRepositoryCloudinary(
          cloudName: '',
          uploadPreset: '',
        );
        await expectLater(
          repoSinConfig.subir(archivoValido.path),
          throwsA(
            isA<AppException>().having(
              (e) => e.mensaje,
              'mensaje',
              contains('no está configurada'),
            ),
          ),
        );
      },
    );
  });
}
