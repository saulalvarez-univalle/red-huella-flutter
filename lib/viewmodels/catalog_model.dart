import '../data/repositories/mascota_repository.dart';
import '../models/mascota.dart';
import 'screen_model.dart';

class CatalogModel extends ScreenModel {
  CatalogModel(this._repository);

  final MascotaRepository _repository;
  List<Mascota> pets = const [];

  Future<bool> load() => run(() async {
    pets = await _repository.listarDisponibles();
  });
}
