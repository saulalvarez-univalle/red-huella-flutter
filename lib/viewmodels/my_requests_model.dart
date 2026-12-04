import '../data/repositories/solicitud_repository.dart';
import '../models/solicitud_adopcion.dart';
import 'screen_model.dart';

class MyRequestsModel extends ScreenModel {
  MyRequestsModel(this._repository);

  final SolicitudRepository _repository;
  List<SolicitudAdopcion> requests = const [];

  Future<bool> load() => run(() async {
    requests = await _repository.misSolicitudes();
  });
}
