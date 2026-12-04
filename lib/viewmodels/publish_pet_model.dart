import 'package:image_picker/image_picker.dart';

import '../core/app_exception.dart';
import '../data/repositories/imagen_repository.dart';
import '../data/repositories/mascota_repository.dart';
import '../data/repositories/refugio_repository.dart';
import '../models/mascota.dart';
import '../models/usuario.dart';
import 'screen_model.dart';

class PublishPetModel extends ScreenModel {
  PublishPetModel(this._pets, this._refuges, this._images, this.user);

  final MascotaRepository _pets;
  final RefugioRepository _refuges;
  final ImagenRepository _images;
  final Usuario user;
  XFile? photo;
  String? petId;

  Future<bool> pickPhoto() => run(() async {
    final selected = await ImagePicker().pickImage(source: ImageSource.gallery);
    if (selected != null) photo = selected;
  });

  Future<bool> submit(NuevaMascota draft) => run(() async {
    final selected = photo;
    if (selected == null) {
      throw const AppException('Elige una foto para publicar.');
    }
    final refuge = user.esRefugio ? await _refuges.delUsuario(user.uid) : null;
    if (refuge == null || !refuge.esVisible) {
      throw const AppException(
        'Necesitas un refugio activo y verificado para publicar.',
      );
    }
    final url = await _images.subir(selected.path);
    petId = await _pets.publicar(
      albergueId: refuge.id,
      datos: NuevaMascota(
        nombre: draft.nombre,
        especie: draft.especie,
        raza: draft.raza,
        edadAproximada: draft.edadAproximada,
        sexo: draft.sexo,
        tamano: draft.tamano,
        descripcion: draft.descripcion,
        fotoUrl: url,
      ),
    );
  });
}
