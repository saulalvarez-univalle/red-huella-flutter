import 'dart:async';

import '../../core/app_exception.dart';
import '../../models/favorito.dart';
import '../../models/mascota.dart';
import '../../models/refugio.dart';
import '../../models/solicitud_adopcion.dart';
import '../../models/usuario.dart';
import '../repositories/auth_repository.dart';
import '../repositories/favorito_repository.dart';
import '../repositories/imagen_repository.dart';
import '../repositories/mascota_repository.dart';
import '../repositories/refugio_repository.dart';
import '../repositories/solicitud_repository.dart';

class FakeAuthRepository implements AuthRepository {
  final _changes = StreamController<Usuario?>.broadcast();
  final Map<String, ({Usuario user, String password})> _accounts = {
    'adoptante@redhuella.test': (
      user: const Usuario(
        uid: 'adopter',
        nombreCompleto: 'Ana Demo',
        email: 'adoptante@redhuella.test',
        rol: Usuario.rolAdoptante,
      ),
      password: 'demo123',
    ),
    'refugio@redhuella.test': (
      user: const Usuario(
        uid: 'shelter-1',
        nombreCompleto: 'Refugio Demo',
        email: 'refugio@redhuella.test',
        rol: Usuario.rolRefugio,
      ),
      password: 'demo123',
    ),
  };

  @override
  Usuario? get usuarioActual => _current;
  Usuario? _current;

  @override
  Stream<Usuario?> cambiosDeSesion() => Stream.multi((controller) {
    controller.add(_current);
    final subscription = _changes.stream.listen(
      controller.add,
      onDone: controller.close,
    );
    controller.onCancel = subscription.cancel;
  });

  Usuario _signIn(Usuario user) {
    _current = user;
    _changes.add(user);
    return user;
  }

  @override
  Future<Usuario> iniciarSesion({
    required String email,
    required String password,
  }) async {
    final account = _accounts[email.trim().toLowerCase()];
    if (account == null || account.password != password) {
      throw const AppException('El correo o la contraseña son incorrectos.');
    }
    return _signIn(account.user);
  }

  @override
  Future<Usuario> registrarAdoptante({
    required String nombreCompleto,
    required String email,
    required String password,
  }) async {
    final normalizedEmail = email.trim().toLowerCase();
    if (_accounts.containsKey(normalizedEmail)) {
      throw const AppException('Ya existe una cuenta con ese correo.');
    }
    final user = Usuario(
      uid: 'adopter-${_accounts.length}',
      nombreCompleto: nombreCompleto,
      email: normalizedEmail,
      rol: Usuario.rolAdoptante,
    );
    _accounts[normalizedEmail] = (user: user, password: password);
    return _signIn(user);
  }

  /// Correos a los que se pidió recuperar la contraseña (para las pruebas).
  final recuperaciones = <String>[];

  @override
  Future<void> enviarRecuperacion(String email) async {
    recuperaciones.add(email.trim().toLowerCase());
  }

  @override
  Future<void> cerrarSesion() async {
    _current = null;
    _changes.add(null);
  }

  Future<void> close() => _changes.close();
}

class FakeRefugioRepository implements RefugioRepository {
  final refuges = [
    for (final (id, name, address) in [
      (1, 'Patitas del Sur', 'Zona Sur, La Paz'),
      (2, 'Hogar Andino', 'Sopocachi, La Paz'),
      (3, 'Huellas del Valle', 'Cercado, Cochabamba'),
    ])
      Refugio(
        id: 'refuge-$id',
        userId: 'shelter-$id',
        nombreRefugio: name,
        descripcion: 'Refugio de demostración',
        direccion: address,
        telefonoContacto: '7000000$id',
        departamentoId: id == 3 ? 'CB' : 'LP',
        latitud: id == 3 ? -17.39 : -16.50,
        longitud: id == 3 ? -66.16 : -68.13,
        estadoVerificacion: 'Verificado',
        activo: true,
      ),
  ];

  @override
  Future<Refugio> obtener(String id) async =>
      refuges.where((refuge) => refuge.id == id).firstOrNull ??
      (throw const AppException('No se encontró el refugio.'));

  @override
  Future<Refugio?> delUsuario(String userId) async =>
      refuges.where((refuge) => refuge.userId == userId).firstOrNull;
}

class FakeMascotaRepository implements MascotaRepository {
  FakeMascotaRepository(this._refuges, this._auth);

  final RefugioRepository _refuges;
  final AuthRepository _auth;
  final _pets = [
    for (final (id, name, species) in [
      (1, 'Luna', 'Perro'),
      (2, 'Nube', 'Gato'),
      (3, 'Sol', 'Perro'),
      (4, 'Mora', 'Gato'),
      (5, 'Coco', 'Perro'),
      (6, 'Canela', 'Gato'),
    ])
      Mascota(
        id: 'pet-$id',
        albergueId: 'refuge-${(id + 1) ~/ 2}',
        nombre: name,
        especie: species,
        raza: 'Mestiza',
        edadAproximada: 2,
        sexo: id.isOdd ? 'Hembra' : 'Macho',
        tamano: 'Mediano',
        descripcion: 'Busca un hogar responsable.',
        fotosUrls: const [],
        estadoAdopcion: 'Disponible',
        activo: true,
      ),
  ];

  @override
  Future<List<Mascota>> listarDisponibles() async {
    final visible = <Mascota>[];
    for (final pet in _pets) {
      if (pet.disponible &&
          (await _refuges.obtener(pet.albergueId)).esVisible) {
        visible.add(pet);
      }
    }
    return visible;
  }

  @override
  Future<Mascota> obtener(String id) async =>
      _pets.where((pet) => pet.id == id).firstOrNull ??
      (throw const AppException('No se encontró la mascota.'));

  @override
  Future<String> publicar({
    required String albergueId,
    required NuevaMascota datos,
  }) async {
    final refuge = await _refuges.obtener(albergueId);
    final user = _auth.usuarioActual;
    if (user?.esRefugio != true ||
        refuge.userId != user?.uid ||
        !refuge.esVisible) {
      throw const AppException(
        'Solo el refugio verificado puede publicar aquí.',
      );
    }
    final id = 'pet-${_pets.length + 1}';
    _pets.add(
      Mascota(
        id: id,
        albergueId: albergueId,
        nombre: datos.nombre,
        especie: datos.especie,
        raza: datos.raza,
        edadAproximada: datos.edadAproximada,
        sexo: datos.sexo,
        tamano: datos.tamano,
        descripcion: datos.descripcion,
        fotosUrls: [datos.fotoUrl],
        estadoAdopcion: 'Disponible',
        activo: true,
        fechaRegistro: DateTime.now(),
      ),
    );
    return id;
  }
}

class FakeSolicitudRepository implements SolicitudRepository {
  FakeSolicitudRepository(this._auth, this._pets);

  final AuthRepository _auth;
  final MascotaRepository _pets;
  final _requests = <SolicitudAdopcion>[];

  String get _userId =>
      _auth.usuarioActual?.uid ??
      (throw const AppException(
        'Inicia sesión para consultar tus solicitudes.',
      ));

  @override
  Future<String> crear({
    required Mascota mascota,
    required DatosSolicitante datos,
  }) async {
    final userId = _userId;
    final pet = await _pets.obtener(mascota.id);
    if (_auth.usuarioActual?.uid != userId) {
      throw const AppException('Tu sesión cambió. Vuelve a intentar.');
    }
    if (!pet.disponible) {
      throw const AppException('La mascota ya no está disponible.');
    }
    if (_requests.any(
      (request) =>
          request.adoptanteUserId == userId &&
          request.mascotaId == pet.id &&
          ['Pendiente', 'Aprobada'].contains(request.estado),
    )) {
      throw const SolicitudDuplicadaException();
    }
    final id = 'request-${_requests.length + 1}';
    _requests.add(
      SolicitudAdopcion(
        id: id,
        adoptanteUserId: userId,
        mascotaId: pet.id,
        albergueId: pet.albergueId,
        datos: datos,
        estado: 'Pendiente',
        mascotaNombre: pet.nombre,
        fechaSolicitud: DateTime.now(),
      ),
    );
    return id;
  }

  @override
  Future<List<SolicitudAdopcion>> misSolicitudes() async {
    final userId = _userId;
    return _requests.reversed
        .where((request) => request.adoptanteUserId == userId)
        .toList();
  }
}

class FakeFavoriteRepository implements FavoritoRepository {
  final _favorites = <(String, String), Favorito>{};

  @override
  Future<List<Favorito>> listar(String userId) async =>
      _favorites.values.where((favorite) => favorite.userId == userId).toList()
        ..sort((a, b) => b.fechaAgregado.compareTo(a.fechaAgregado));

  @override
  Future<bool> esFavorito(String userId, String mascotaId) async =>
      _favorites.containsKey((userId, mascotaId));

  @override
  Future<void> agregar(Favorito favorito) async {
    _favorites[(favorito.userId, favorito.mascotaId)] = favorito;
  }

  @override
  Future<void> quitar(String userId, String mascotaId) async {
    _favorites.remove((userId, mascotaId));
  }
}

class FakeImagenRepository implements ImagenRepository {
  @override
  Future<String> subir(
    String rutaArchivo, {
    void Function(double)? alProgresar,
  }) async {
    if (rutaArchivo.trim().isEmpty) {
      throw const AppException('Elige una foto para publicar.');
    }
    alProgresar?.call(1);
    return Uri.file(rutaArchivo).toString();
  }
}
