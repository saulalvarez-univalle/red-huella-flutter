import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../viewmodels/catalog_model.dart';
import '../viewmodels/session_model.dart';
import '../widgets/pet_photo.dart';
import '../widgets/empty_state.dart';
import '../widgets/screen_state.dart';

enum _Action { favorites, requests, publish, signOut }

class CatalogView extends StatelessWidget {
  const CatalogView({super.key});

  @override
  Widget build(BuildContext context) {
    final model = context.watch<CatalogModel>();
    final session = context.watch<SessionModel>();
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mascotas en adopción'),
        actions: [
          PopupMenuButton<_Action>(
            tooltip: 'Opciones',
            enabled: !session.loading,
            onSelected: (action) async {
              switch (action) {
                case _Action.favorites:
                  await context.push('/favoritos');
                case _Action.requests:
                  await context.push('/mis-solicitudes');
                case _Action.publish:
                  final published = await context.push<bool>('/publicar');
                  if (published == true && context.mounted) await model.load();
                case _Action.signOut:
                  final success = await session.signOut();
                  if (!success && context.mounted && session.error != null) {
                    ScaffoldMessenger.of(context)
                        .showSnackBar(SnackBar(content: Text(session.error!)));
                  }
              }
            },
            itemBuilder: (_) => [
              const PopupMenuItem(
                value: _Action.favorites,
                child: Text('Favoritos'),
              ),
              const PopupMenuItem(
                value: _Action.requests,
                child: Text('Mis solicitudes'),
              ),
              if (session.user?.esRefugio == true)
                const PopupMenuItem(
                  value: _Action.publish,
                  child: Text('Publicar mascota'),
                ),
              const PopupMenuItem(
                value: _Action.signOut,
                child: Text('Cerrar sesión'),
              ),
            ],
          ),
        ],
      ),
      body: ScreenState(
        model: model,
        retry: model.load,
        child: RefreshIndicator(
          onRefresh: model.load,
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(12),
            children: [
              if (!model.loading && model.error == null && model.pets.isEmpty)
                const EmptyState(
                  icon: Icons.pets,
                  title: 'Por ahora no hay mascotas disponibles.',
                  hint: 'Desliza hacia abajo para actualizar la lista.',
                ),
              for (final pet in model.pets)
                Card(
                  child: ListTile(
                    leading: SizedBox.square(
                      dimension: 48,
                      child: PetPhoto(pet.fotoPrincipal),
                    ),
                    title: Text(pet.nombre),
                    subtitle: Text('${pet.especie} · ${pet.raza}'),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => context.push(
                      '/mascotas/${Uri.encodeComponent(pet.id)}',
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
