import '../data/repositories/favorito_repository.dart';
import '../models/favorito.dart';
import 'screen_model.dart';

class FavoritesModel extends ScreenModel {
  FavoritesModel(this._repository, this.userId);

  final FavoritoRepository _repository;
  final String userId;
  List<Favorito> favorites = const [];

  Future<bool> load() => run(() async {
    favorites = await _repository.listar(userId);
  });

  Future<bool> remove(String petId) => run(() async {
    await _repository.quitar(userId, petId);
    favorites = favorites
        .where((favorite) => favorite.mascotaId != petId)
        .toList();
  });
}
