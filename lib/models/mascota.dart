/// Mascota de Firestore `mascotas/{id}`.
class Mascota {
  const Mascota({
    required this.id,
    required this.albergueId,
    required this.nombre,
    required this.especie,
    required this.raza,
    required this.edadAproximada,
    required this.sexo,
    required this.tamano,
    required this.descripcion,
    required this.fotosUrls,
    required this.estadoAdopcion,
    required this.activo,
    this.fechaRegistro,
  });

  final String id;
  final String albergueId;
  final String nombre;
  final String especie;
  final String raza;
  final int edadAproximada;
  final String sexo;
  final String tamano;
  final String descripcion;
  final List<String> fotosUrls;

  /// `Disponible`, `En proceso`, `Adoptada` o `No disponible`.
  final String estadoAdopcion;
  final bool activo;
  final DateTime? fechaRegistro;

  String? get fotoPrincipal => fotosUrls.isEmpty ? null : fotosUrls.first;
  bool get disponible => activo && estadoAdopcion == 'Disponible';

  factory Mascota.fromMap(String id, Map<String, dynamic> m) => Mascota(
        id: id,
        albergueId: (m['albergueId'] ?? '') as String,
        nombre: (m['nombre'] ?? '') as String,
        especie: (m['especie'] ?? '') as String,
        raza: (m['raza'] ?? '') as String,
        edadAproximada: (m['edadAproximada'] as num?)?.toInt() ?? 0,
        sexo: (m['sexo'] ?? '') as String,
        tamano: (m['tamano'] ?? '') as String,
        descripcion: (m['descripcion'] ?? '') as String,
        fotosUrls: List<String>.from((m['fotosUrls'] ?? const []) as List),
        estadoAdopcion: (m['estadoAdopcion'] ?? 'Disponible') as String,
        activo: m['activo'] != false,
        fechaRegistro: m['fechaRegistro'] is DateTime
            ? m['fechaRegistro'] as DateTime
            : null,
      );
}

/// Datos que llena el refugio al publicar (la foto llega ya subida).
class NuevaMascota {
  const NuevaMascota({
    required this.nombre,
    required this.especie,
    required this.raza,
    required this.edadAproximada,
    required this.sexo,
    required this.tamano,
    required this.descripcion,
    required this.fotoUrl,
  });

  final String nombre;
  final String especie;
  final String raza;
  final int edadAproximada;
  final String sexo;
  final String tamano;
  final String descripcion;
  final String fotoUrl;
}
