import '../core/app_exception.dart';
import '../data/repositories/favorito_repository.dart';
import '../data/repositories/mascota_repository.dart';
import '../data/repositories/refugio_repository.dart';
import '../models/favorito.dart';
import '../models/mascota.dart';
import '../models/refugio.dart';
import 'screen_model.dart';

class PetDetailModel extends ScreenModel {
  PetDetailModel(
    this._pets,
    this._refuges,
    this._favorites,
    this.userId,
    this.petId,
  );

  final MascotaRepository _pets;
  final RefugioRepository _refuges;
  final FavoritoRepository _favorites;
  final String userId;
  final String petId;

  Mascota? pet;
  Refugio? refuge;
  bool favorite = false;

  Future<bool> load() => run(() async {
    final loadedPet = await _pets.obtener(petId);
    final loadedRefuge = await _refuges.obtener(loadedPet.albergueId);
    if (!loadedRefuge.esVisible) {
      throw const AppException(
        'El refugio de esta mascota no está disponible.',
      );
    }
    favorite = await _favorites.esFavorito(userId, petId);
    pet = loadedPet;
    refuge = loadedRefuge;
  });

  Future<bool> toggleFavorite() => run(() async {
    final currentPet = pet;
    final currentRefuge = refuge;
    if (currentPet == null || currentRefuge == null) return;
    if (favorite) {
      await _favorites.quitar(userId, petId);
    } else {
      await _favorites.agregar(
        Favorito(
          mascotaId: petId,
          userId: userId,
          nombre: currentPet.nombre,
          especie: currentPet.especie,
          fotoUrl: currentPet.fotoPrincipal,
          refugioNombre: currentRefuge.nombreRefugio,
          fechaAgregado: DateTime.now(),
        ),
      );
    }
    favorite = !favorite;
  });
}
