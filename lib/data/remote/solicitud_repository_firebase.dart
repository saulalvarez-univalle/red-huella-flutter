import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../core/app_exception.dart';
import '../../models/mascota.dart';
import '../../models/solicitud_adopcion.dart';
import '../repositories/solicitud_repository.dart';
import 'firebase_config.dart';

/// Implementación de [SolicitudRepository] sobre Cloud Firestore
/// (`solicitudes_adopcion`).
///
/// Usa un único `where()` por consulta (`adoptanteUserId`) y filtra/ordena en
/// memoria para no requerir índices compuestos y cumplir las reglas de
/// privacidad.
class SolicitudRepositoryFirebase implements SolicitudRepository {
  SolicitudRepositoryFirebase({
    FirebaseAuth? auth,
    FirebaseFirestore? firestore,
  })  : _auth = auth ?? FirebaseAuth.instance,
        _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseAuth _auth;
  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> get _solicitudes =>
      _firestore.collection('solicitudes_adopcion');

  String _uidActual() {
    final uid = _auth.currentUser?.uid;
    if (uid == null || uid.isEmpty) {
      throw const AppException('Debes iniciar sesión para continuar.');
    }
    return uid;
  }

  @override
  Future<String> crear({
    required Mascota mascota,
    required DatosSolicitante datos,
  }) async {
    try {
      final uid = _uidActual();

      if (!mascota.disponible) {
        throw const AppException(
          'Esta mascota ya no está disponible para adopción.',
        );
      }

      final existentes = await _solicitudes
          .where('adoptanteUserId', isEqualTo: uid)
          .get();

      final tieneSolicitudActiva = existentes.docs.any((doc) {
        final data = doc.data();
        final estado = (data['estado'] ?? '') as String;
        return data['mascotaId'] == mascota.id &&
            (estado == 'Pendiente' || estado == 'Aprobada');
      });

      if (tieneSolicitudActiva) {
        throw const AppException(
          'Ya tienes una solicitud activa para esta mascota.',
        );
      }

      final docRef = await _solicitudes.add({
        'adoptanteUserId': uid,
        'mascotaId': mascota.id,
        'albergueId': mascota.albergueId,
        'mascotaNombre': mascota.nombre,
        'datosSolicitante': datos.toMap(),
        'estado': 'Pendiente',
        'fechaSolicitud': FieldValue.serverTimestamp(),
      });
      return docRef.id;
    } catch (error) {
      throw traducirErrorFirebase(
        error,
        mensajePorDefecto: 'No se pudo registrar tu solicitud de adopción.',
      );
    }
  }

  @override
  Future<List<SolicitudAdopcion>> misSolicitudes() async {
    try {
      final uid = _uidActual();
      final snap = await _solicitudes
          .where('adoptanteUserId', isEqualTo: uid)
          .get();

      final lista = snap.docs.map(_aModelo).toList()
        ..sort(_compararRecientesPrimero);
      return lista;
    } catch (error) {
      throw traducirErrorFirebase(
        error,
        mensajePorDefecto: 'No se pudieron cargar tus solicitudes.',
      );
    }
  }

  static SolicitudAdopcion _aModelo(
    QueryDocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final data = doc.data();
    final datosCrudos = data['datosSolicitante'];
    final mapaDatos = datosCrudos is Map
        ? Map<String, dynamic>.from(datosCrudos)
        : const <String, dynamic>{};

    final fechaCruda = data['fechaSolicitud'];
    final DateTime? fechaSolicitud = switch (fechaCruda) {
      Timestamp ts => ts.toDate(),
      DateTime dt => dt,
      _ => null,
    };

    return SolicitudAdopcion(
      id: doc.id,
      adoptanteUserId: (data['adoptanteUserId'] ?? '') as String,
      mascotaId: (data['mascotaId'] ?? '') as String,
      albergueId: (data['albergueId'] ?? '') as String,
      datos: DatosSolicitante.fromMap(mapaDatos),
      estado: (data['estado'] ?? 'Pendiente') as String,
      mascotaNombre: (data['mascotaNombre'] ?? '') as String,
      fechaSolicitud: fechaSolicitud,
    );
  }

  static int _compararRecientesPrimero(
    SolicitudAdopcion a,
    SolicitudAdopcion b,
  ) {
    final fa = a.fechaSolicitud;
    final fb = b.fechaSolicitud;
    if (fa != null && fb != null) {
      return fb.compareTo(fa);
    }
    if (fa != null) return -1;
    if (fb != null) return 1;
    return a.id.compareTo(b.id);
  }
}
