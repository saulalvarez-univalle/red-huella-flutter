import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:path/path.dart' as p;

import '../../core/app_exception.dart';
import '../repositories/imagen_repository.dart';

/// Implementación de [ImagenRepository] con subida *unsigned* a Cloudinary.
///
/// Solo utiliza `cloud_name` y `upload_preset` (valores públicos leídos por
/// `--dart-define`). Nunca incluye ni solicita un API Secret.
class ImagenRepositoryCloudinary implements ImagenRepository {
  ImagenRepositoryCloudinary({
    http.Client? cliente,
    String? cloudName,
    String? uploadPreset,
    String? carpeta,
  }) : _cliente = cliente ?? http.Client(),
       cloudName = (cloudName ?? defaultCloudName).trim(),
       uploadPreset = (uploadPreset ?? defaultUploadPreset).trim(),
       carpeta = (carpeta ?? carpetaPorDefecto).trim();

  // Sin valores por defecto: la cuenta Cloudinary es propia de Red Huella
  // Flutter y se configura con --dart-define. Sin configuración, la subida
  // muestra un error claro en lugar de usar la nube de otro proyecto.
  static const String defaultCloudName = String.fromEnvironment(
    'CLOUDINARY_CLOUD_NAME',
    defaultValue: '',
  );

  static const String defaultUploadPreset = String.fromEnvironment(
    'CLOUDINARY_UPLOAD_PRESET',
    defaultValue: '',
  );

  static const String carpetaPorDefecto = 'redhuella-flutter-demo';

  /// Tamaño máximo permitido por imagen (5 MB).
  static const int tamanoMaximoBytes = 5 * 1024 * 1024;

  static const Set<String> extensionesPermitidas = {
    '.jpg',
    '.jpeg',
    '.png',
    '.webp',
  };

  final http.Client _cliente;
  final String cloudName;
  final String uploadPreset;
  final String carpeta;

  /// URL del endpoint de subida de imágenes de Cloudinary.
  Uri get endpoint =>
      Uri.parse('https://api.cloudinary.com/v1_1/$cloudName/image/upload');

  /// Construye la petición `multipart/form-data` para subir [rutaArchivo].
  ///
  /// Expuesto para permitir pruebas unitarias del armado de la petición sin
  /// tráfico de red.
  Future<http.MultipartRequest> construirPeticion(
    String rutaArchivo, {
    void Function(double)? alProgresar,
  }) async {
    _validarConfiguracion();
    await _validarArchivo(rutaArchivo);

    final peticion = _MultipartRequestConProgreso(
      'POST',
      endpoint,
      alProgresar: alProgresar,
    );
    peticion.fields['upload_preset'] = uploadPreset;
    if (carpeta.isNotEmpty) {
      peticion.fields['folder'] = carpeta;
    }
    peticion.files.add(await http.MultipartFile.fromPath('file', rutaArchivo));
    return peticion;
  }

  @override
  Future<String> subir(
    String rutaArchivo, {
    void Function(double)? alProgresar,
  }) async {
    try {
      final peticion = await construirPeticion(
        rutaArchivo,
        alProgresar: alProgresar,
      );

      alProgresar?.call(0);
      final respuestaStream = await _cliente.send(peticion);
      final respuesta = await http.Response.fromStream(respuestaStream);

      if (respuesta.statusCode < 200 || respuesta.statusCode >= 300) {
        final detalle = _extraerMensajeError(respuesta.body);
        throw AppException(
          detalle.isNotEmpty ? 'Cloudinary rechazó la imagen: $detalle' : 'No se pudo subir la imagen. Revisa tu conexión e intenta de nuevo.',
        );
      }

      final cuerpo = jsonDecode(respuesta.body);
      if (cuerpo is! Map<String, dynamic>) {
        throw const AppException(
          'Cloudinary devolvió una respuesta inesperada.',
        );
      }

      final urlSegura = cuerpo['secure_url'];
      if (urlSegura is! String || urlSegura.trim().isEmpty) {
        throw const AppException(
          'Cloudinary no devolvió la dirección de la imagen.',
        );
      }

      alProgresar?.call(1);
      return urlSegura;
    } on AppException {
      rethrow;
    } on SocketException catch (error) {
      throw AppException(
        'Sin conexión a internet. No se pudo subir la imagen.',
        causa: error,
      );
    } on TimeoutException catch (error) {
      throw AppException(
        'La subida de la imagen tardó demasiado. Intenta nuevamente.',
        causa: error,
      );
    } on http.ClientException catch (error) {
      throw AppException(
        'Error de conexión al subir la imagen. Intenta nuevamente.',
        causa: error,
      );
    } on FormatException catch (error) {
      throw AppException(
        'La respuesta de Cloudinary no tiene un formato válido.',
        causa: error,
      );
    } catch (error) {
      throw AppException(
        'No se pudo subir la imagen. Intenta nuevamente.',
        causa: error,
      );
    }
  }

  void _validarConfiguracion() {
    if (cloudName.isEmpty || uploadPreset.isEmpty) {
      throw const AppException(
        'La subida de imágenes a Cloudinary no está configurada.',
      );
    }
  }

  Future<void> _validarArchivo(String rutaArchivo) async {
    final rutaLimpia = rutaArchivo.trim();
    if (rutaLimpia.isEmpty) {
      throw const AppException('Selecciona una imagen antes de subir.');
    }

    final archivo = File(rutaLimpia);
    if (!await archivo.exists()) {
      throw const AppException('No se encontró el archivo de imagen elegido.');
    }

    final extension = p.extension(rutaLimpia).toLowerCase();
    if (!extensionesPermitidas.contains(extension)) {
      throw const AppException(
        'Solo se permiten imágenes en formato JPG, PNG o WEBP.',
      );
    }

    final tamano = await archivo.length();
    if (tamano <= 0) {
      throw const AppException('El archivo de imagen está vacío.');
    }
    if (tamano > tamanoMaximoBytes) {
      throw const AppException('La imagen debe pesar menos de 5 MB.');
    }
  }

  static String _extraerMensajeError(String cuerpo) {
    if (cuerpo.trim().isEmpty) return '';
    try {
      final datos = jsonDecode(cuerpo);
      if (datos is Map<String, dynamic>) {
        final error = datos['error'];
        if (error is Map<String, dynamic> && error['message'] is String) {
          return (error['message'] as String).trim();
        }
      }
    } catch (_) {
      // Algunas respuestas de error HTTP no vienen en JSON.
    }
    return '';
  }
}

/// Subclase de [http.MultipartRequest] que notifica progreso de envío entre
/// `0.0` y `1.0` al consumir el flujo de bytes.
class _MultipartRequestConProgreso extends http.MultipartRequest {
  _MultipartRequestConProgreso(super.method, super.url, {this.alProgresar});

  final void Function(double)? alProgresar;

  @override
  http.ByteStream finalize() {
    final flujo = super.finalize();
    final callback = alProgresar;
    if (callback == null) {
      return flujo;
    }

    final total = contentLength;
    var enviados = 0;

    return http.ByteStream(
      flujo.transform(
        StreamTransformer<List<int>, List<int>>.fromHandlers(
          handleData: (bloque, sink) {
            enviados += bloque.length;
            if (total > 0) {
              callback((enviados / total).clamp(0.0, 1.0));
            }
            sink.add(bloque);
          },
        ),
      ),
    );
  }
}
