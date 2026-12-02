/// Perfil guardado en Firestore `users/{uid}` (mismo modelo que Red Huella).
class Usuario {
  const Usuario({
    required this.uid,
    required this.nombreCompleto,
    required this.email,
    required this.rol,
  });

  final String uid;
  final String nombreCompleto;
  final String email;

  /// Valor exacto: `Adoptante` o `Albergue/Refugio` en esta app.
  final String rol;

  static const rolAdoptante = 'Adoptante';
  static const rolRefugio = 'Albergue/Refugio';

  bool get esRefugio => rol == rolRefugio;

  factory Usuario.fromMap(String uid, Map<String, dynamic> m) => Usuario(
        uid: uid,
        nombreCompleto: (m['nombreCompleto'] ?? '') as String,
        email: (m['email'] ?? '') as String,
        rol: (m['rol'] ?? rolAdoptante) as String,
      );
}
