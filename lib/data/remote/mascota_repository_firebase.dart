import 'package:cloud_firestore/cloud_firestore.dart';

import '../../core/app_exception.dart';
import '../../models/mascota.dart';
import '../../models/refugio.dart';
import '../repositories/mascota_repository.dart';
import 'firebase_config.dart';

/// Implementación de [MascotaRepository] sobre Cloud Firestore (`mascotas`).
///
/// Cada consulta utiliza un único `where()` y aplica el resto de los filtros
/// (visibilidad del refugio, estado activo y orden) en memoria.
class MascotaRepositoryFirebase implements MascotaRepository {
  MascotaRepositoryFirebase({FirebaseFirestore? firestore})
    : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> get _mascotas =>
      _firestore.collection('mascotas');

  CollectionReference<Map<String, dynamic>> get _albergues =>
      _firestore.collection('albergues');

  @override
  Future<List<Mascota>> listarDisponibles() async {
    try {
      final snapRefugios = await _albergues
          .where('estadoVerificacion', isEqualTo: 'Verificado')
          .get();

      final refugiosVisibles = <String>{
        for (final doc in snapRefugios.docs)
          if (Refugio.fromMap(doc.id, doc.data()).esVisible) doc.id,
      };

      if (refugiosVisibles.isEmpty) {
        return const [];
      }

      final snapMascotas = await _mascotas
          .where('estadoAdopcion', isEqualTo: 'Disponible')
          .get();

      final disponibles =
          snapMascotas.docs
              .map(
                (doc) => Mascota.fromMap(doc.id, _normalizarMapa(doc.data())),
              )
              .where(
                (mascota) =>
                    mascota.disponible &&
                    refugiosVisibles.contains(mascota.albergueId),
              )
              .toList()
            ..sort(_compararRecientesPrimero);

      return disponibles;
    } catch (error) {
      throw traducirErrorFirebase(
        error,
        mensajePorDefecto: 'No se pudo cargar el catálogo de mascotas.',
      );
    }
  }

  @override
  Future<Mascota> obtener(String id) async {
    try {
      final doc = await _mascotas.doc(id).get();
      final data = doc.data();
      if (!doc.exists || data == null) {
        throw const AppException('No se encontró la mascota solicitada.');
      }

      final mascota = Mascota.fromMap(doc.id, _normalizarMapa(data));
      if (!mascota.activo) {
        throw const AppException('Esta publicación ya no está disponible.');
      }

      final refugioDoc = await _albergues.doc(mascota.albergueId).get();
      final refugioData = refugioDoc.data();
      if (!refugioDoc.exists ||
          refugioData == null ||
          !Refugio.fromMap(refugioDoc.id, refugioData).esVisible) {
        throw const AppException('Esta publicación no está disponible.');
      }

      return mascota;
    } catch (error) {
      throw traducirErrorFirebase(
        error,
        mensajePorDefecto: 'No se pudo cargar el detalle de la mascota.',
      );
    }
  }

  @override
  Future<String> publicar({
    required String albergueId,
    required NuevaMascota datos,
  }) async {
    try {
      final docRef = await _mascotas.add({
        'albergueId': albergueId,
        'nombre': datos.nombre.trim(),
        'especie': datos.especie.trim(),
        'raza': datos.raza.trim(),
        'edadAproximada': datos.edadAproximada,
        'sexo': datos.sexo.trim(),
        'tamano': datos.tamano.trim(),
        'descripcion': datos.descripcion.trim(),
        'fotosUrls': [datos.fotoUrl.trim()],
        'estadoAdopcion': 'Disponible',
        'activo': true,
        'fechaRegistro': FieldValue.serverTimestamp(),
      });
      return docRef.id;
    } catch (error) {
      throw traducirErrorFirebase(
        error,
        mensajePorDefecto: 'No se pudo publicar la mascota.',
      );
    }
  }

  static Map<String, dynamic> _normalizarMapa(Map<String, dynamic> data) {
    final copia = Map<String, dynamic>.from(data);
    final fecha = copia['fechaRegistro'];
    if (fecha is Timestamp) {
      copia['fechaRegistro'] = fecha.toDate();
    }
    return copia;
  }

  static int _compararRecientesPrimero(Mascota a, Mascota b) {
    final fa = a.fechaRegistro;
    final fb = b.fechaRegistro;
    if (fa != null && fb != null) {
      return fb.compareTo(fa);
    }
    if (fa != null) return -1;
    if (fb != null) return 1;
    return a.nombre.toLowerCase().compareTo(b.nombre.toLowerCase());
  }
}
