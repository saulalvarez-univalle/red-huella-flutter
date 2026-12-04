import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../viewmodels/pet_detail_model.dart';
import '../widgets/pet_photo.dart';
import '../widgets/screen_state.dart';

class PetDetailView extends StatelessWidget {
  const PetDetailView({super.key});

  @override
  Widget build(BuildContext context) {
    final model = context.watch<PetDetailModel>();
    final pet = model.pet;
    final refuge = model.refuge;
    return Scaffold(
      appBar: AppBar(title: Text(pet?.nombre ?? 'Detalle de mascota')),
      body: ScreenState(
        model: model,
        retry: pet == null ? model.load : null,
        child: pet == null || refuge == null
            ? const SizedBox.shrink()
            : ListView(
                padding: const EdgeInsets.all(20),
                children: [
                  SizedBox(height: 220, child: PetPhoto(pet.fotoPrincipal)),
                  const SizedBox(height: 16),
                  Text(
                    '${pet.especie} · ${pet.raza} · ${pet.edadAproximada} años',
                  ),
                  Text('${pet.sexo} · Tamaño ${pet.tamano.toLowerCase()}'),
                  Text(pet.descripcion),
                  const SizedBox(height: 16),
                  Text(
                    refuge.nombreRefugio,
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  Text(refuge.direccion),
                  Text(refuge.telefonoContacto),
                  TextButton.icon(
                    onPressed: () => context.push(
                      '/refugios/${Uri.encodeComponent(refuge.id)}/mapa',
                    ),
                    icon: const Icon(Icons.map_outlined),
                    label: const Text('Ver ubicación'),
                  ),
                  OutlinedButton.icon(
                    onPressed: model.loading ? null : model.toggleFavorite,
                    icon: Icon(
                      model.favorite ? Icons.favorite : Icons.favorite_border,
                    ),
                    label: Text(
                      model.favorite
                          ? 'Quitar de favoritos'
                          : 'Guardar en favoritos',
                    ),
                  ),
                  if (pet.disponible)
                    FilledButton(
                      onPressed: () => context.push(
                        '/mascotas/${Uri.encodeComponent(pet.id)}/solicitud',
                      ),
                      child: const Text('Solicitar adopción'),
                    ),
                ],
              ),
      ),
    );
  }
}
