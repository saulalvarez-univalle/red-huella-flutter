import 'package:cloud_firestore/cloud_firestore.dart';

import '../../core/app_exception.dart';
import '../../models/refugio.dart';
import '../repositories/refugio_repository.dart';
import 'firebase_config.dart';

/// Implementación de [RefugioRepository] sobre Cloud Firestore (`albergues`).
///
/// Usa un solo `where()` por consulta para evitar índices compuestos.
class RefugioRepositoryFirebase implements RefugioRepository {
  RefugioRepositoryFirebase({FirebaseFirestore? firestore})
    : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> get _albergues =>
      _firestore.collection('albergues');

  @override
  Future<Refugio> obtener(String id) async {
    try {
      final doc = await _albergues.doc(id).get();
      final data = doc.data();
      if (!doc.exists || data == null) {
        throw const AppException('No se encontró el refugio solicitado.');
      }

      final refugio = Refugio.fromMap(doc.id, data);
      if (!refugio.esVisible) {
        throw const AppException(
          'Este refugio no está disponible actualmente.',
        );
      }
      return refugio;
    } catch (error) {
      throw traducirErrorFirebase(
        error,
        mensajePorDefecto: 'No se pudo cargar la información del refugio.',
      );
    }
  }

  @override
  Future<Refugio?> delUsuario(String userId) async {
    try {
      final snap = await _albergues.where('userId', isEqualTo: userId).get();
      if (snap.docs.isEmpty) {
        return null;
      }

      final refugios = snap.docs
          .map((doc) => Refugio.fromMap(doc.id, doc.data()))
          .toList();
      for (final refugio in refugios) {
        if (refugio.esVisible) {
          return refugio;
        }
      }
      return refugios.first;
    } catch (error) {
      throw traducirErrorFirebase(
        error,
        mensajePorDefecto: 'No se pudo obtener tu refugio.',
      );
    }
  }
}
