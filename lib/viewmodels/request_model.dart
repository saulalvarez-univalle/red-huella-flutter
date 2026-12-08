import '../core/app_exception.dart';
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

  /// `true` si el envío se rechazó porque ya hay una solicitud activa; la
  /// vista ofrece entonces ir a "Mis solicitudes".
  bool duplicate = false;

  Future<bool> submit(DatosSolicitante data) => run(() async {
    duplicate = false;
    final pet = await _pets.obtener(petId);
    try {
      requestId = await _requests.crear(mascota: pet, datos: data);
    } on SolicitudDuplicadaException {
      duplicate = true;
      rethrow;
    }
  });
}
