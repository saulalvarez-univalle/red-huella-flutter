import '../data/repositories/mascota_repository.dart';
import '../data/repositories/solicitud_repository.dart';
import '../models/solicitud_adopcion.dart';
import 'screen_model.dart';

class RequestModel extends ScreenModel {
  RequestModel(this._pets, this._requests, this.petId);

  final MascotaRepository _pets;
  final SolicitudRepository _requests;
  final String petId;
  String? requestId;

  Future<bool> submit(DatosSolicitante data) => run(() async {
    final pet = await _pets.obtener(petId);
    requestId = await _requests.crear(mascota: pet, datos: data);
  });
}
