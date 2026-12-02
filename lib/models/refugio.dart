/// Refugio de Firestore `albergues/{id}`.
///
/// La latitud y longitud solo alimentan el mapa: nunca se muestran como
/// texto (observación del docente heredada del sistema web).
class Refugio {
  const Refugio({
    required this.id,
    required this.userId,
    required this.nombreRefugio,
    required this.descripcion,
    required this.direccion,
    required this.telefonoContacto,
    required this.departamentoId,
    required this.latitud,
    required this.longitud,
    required this.estadoVerificacion,
    required this.activo,
  });

  final String id;
  final String userId;
  final String nombreRefugio;
  final String descripcion;
  final String direccion;
  final String telefonoContacto;
  final String departamentoId;
  final double latitud;
  final double longitud;
  final String estadoVerificacion;
  final bool activo;

  /// Regla de visibilidad pública de Red Huella.
  bool get esVisible => estadoVerificacion == 'Verificado' && activo;

  factory Refugio.fromMap(String id, Map<String, dynamic> m) => Refugio(
        id: id,
        userId: (m['userId'] ?? '') as String,
        nombreRefugio: (m['nombreRefugio'] ?? '') as String,
        descripcion: (m['descripcion'] ?? '') as String,
        direccion: (m['direccion'] ?? '') as String,
        telefonoContacto: (m['telefonoContacto'] ?? '') as String,
        departamentoId: (m['departamentoId'] ?? '') as String,
        latitud: (m['latitud'] as num?)?.toDouble() ?? 0,
        longitud: (m['longitud'] as num?)?.toDouble() ?? 0,
        estadoVerificacion: (m['estadoVerificacion'] ?? '') as String,
        activo: m['activo'] != false,
      );
}
