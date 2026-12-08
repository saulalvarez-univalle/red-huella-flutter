import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../viewmodels/favorites_model.dart';
import '../widgets/pet_photo.dart';
import '../widgets/empty_state.dart';
import '../widgets/screen_state.dart';

class FavoritesView extends StatelessWidget {
  const FavoritesView({super.key});

  @override
  Widget build(BuildContext context) {
    final model = context.watch<FavoritesModel>();
    return Scaffold(
      appBar: AppBar(title: const Text('Favoritos')),
      body: ScreenState(
        model: model,
        retry: model.load,
        child: ListView(
          padding: const EdgeInsets.all(12),
          children: [
            if (!model.loading &&
                model.error == null &&
                model.favorites.isEmpty)
              const EmptyState(
                icon: Icons.favorite_border,
                title: 'Todavía no guardaste favoritos.',
                hint: 'Abre una mascota y toca "Guardar en favoritos" para '
                    'verla aquí, incluso sin conexión.',
              ),
            for (final favorite in model.favorites)
              ListTile(
                leading: SizedBox.square(
                  dimension: 48,
                  child: PetPhoto(favorite.fotoUrl),
                ),
                title: Text(favorite.nombre),
                subtitle: Text(
                  '${favorite.especie} · ${favorite.refugioNombre}',
                ),
                onTap: () async {
                  await context.push(
                    '/mascotas/${Uri.encodeComponent(favorite.mascotaId)}',
                  );
                  if (context.mounted) await model.load();
                },
                trailing: IconButton(
                  tooltip: 'Quitar de favoritos',
                  onPressed: model.loading
                      ? null
                      : () => model.remove(favorite.mascotaId),
                  icon: const Icon(Icons.delete_outline),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
