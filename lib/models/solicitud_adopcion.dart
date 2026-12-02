/// Solicitud de Firestore `solicitudes_adopcion/{id}`.
///
/// Ciclo heredado de Red Huella: Pendiente → Aprobada | Rechazada |
/// Cancelada; Aprobada → Concretada | Rechazada. La app solo crea
/// solicitudes `Pendiente`; las evalúa el refugio (fuera del sprint).
class SolicitudAdopcion {
  const SolicitudAdopcion({
    required this.id,
    required this.adoptanteUserId,
    required this.mascotaId,
    required this.albergueId,
    required this.datos,
    required this.estado,
    this.mascotaNombre = '',
    this.fechaSolicitud,
  });

  final String id;
  final String adoptanteUserId;
  final String mascotaId;
  final String albergueId;
  final DatosSolicitante datos;
  final String estado;

  /// Copia del nombre para listar sin otra lectura.
  final String mascotaNombre;
  final DateTime? fechaSolicitud;
}

/// Ficha que llena el adoptante (subconjunto de `datosSolicitante`).
class DatosSolicitante {
  const DatosSolicitante({
    required this.nombre,
    required this.telefono,
    required this.tipoVivienda,
    required this.motivacion,
  });

  final String nombre;
  final String telefono;

  /// `Casa`, `Departamento` u `Otro`.
  final String tipoVivienda;
  final String motivacion;

  Map<String, dynamic> toMap() => {
        'nombre': nombre,
        'telefono': telefono,
        'tipoVivienda': tipoVivienda,
        'motivacion': motivacion,
      };

  factory DatosSolicitante.fromMap(Map<String, dynamic> m) => DatosSolicitante(
        nombre: (m['nombre'] ?? '') as String,
        telefono: (m['telefono'] ?? '') as String,
        tipoVivienda: (m['tipoVivienda'] ?? '') as String,
        motivacion: (m['motivacion'] ?? '') as String,
      );
}
