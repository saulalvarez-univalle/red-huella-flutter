import '../core/app_exception.dart';
import '../data/repositories/refugio_repository.dart';
import '../models/refugio.dart';
import 'screen_model.dart';

/// Carga el refugio para mostrar su ubicación en el mapa OSM (RH-07).
/// Solo se muestran refugios verificados y activos, igual que en el catálogo.
class RefugeMapModel extends ScreenModel {
  RefugeMapModel(this._refuges, this.refugeId);

  final RefugioRepository _refuges;
  final String refugeId;
  Refugio? refuge;

  Future<bool> load() => run(() async {
    final loaded = await _refuges.obtener(refugeId);
    if (!loaded.esVisible) {
      throw const AppException('Este refugio no está disponible.');
    }
    refuge = loaded;
  });
}
