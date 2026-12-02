/// Fila de la tabla SQLite `favoritos` (solo en el dispositivo).
///
/// Guarda una copia mínima de la mascota para listarla sin conexión.
class Favorito {
  const Favorito({
    required this.mascotaId,
    required this.userId,
    required this.nombre,
    required this.especie,
    required this.fotoUrl,
    required this.refugioNombre,
    required this.fechaAgregado,
  });

  final String mascotaId;
  final String userId;
  final String nombre;
  final String especie;
  final String? fotoUrl;
  final String refugioNombre;
  final DateTime fechaAgregado;

  Map<String, Object?> toRow() => {
        'mascota_id': mascotaId,
        'user_id': userId,
        'nombre': nombre,
        'especie': especie,
        'foto_url': fotoUrl,
        'refugio_nombre': refugioNombre,
        'fecha_agregado': fechaAgregado.millisecondsSinceEpoch,
      };

  factory Favorito.fromRow(Map<String, Object?> r) => Favorito(
        mascotaId: r['mascota_id']! as String,
        userId: r['user_id']! as String,
        nombre: r['nombre']! as String,
        especie: (r['especie'] ?? '') as String,
        fotoUrl: r['foto_url'] as String?,
        refugioNombre: (r['refugio_nombre'] ?? '') as String,
        fechaAgregado:
            DateTime.fromMillisecondsSinceEpoch(r['fecha_agregado']! as int),
      );
}
