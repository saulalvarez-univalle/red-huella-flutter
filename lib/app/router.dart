import 'dart:async';

import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../core/tema.dart';
import '../data/repositories/auth_repository.dart';
import '../data/repositories/favorito_repository.dart';
import '../data/repositories/imagen_repository.dart';
import '../data/repositories/mascota_repository.dart';
import '../data/repositories/refugio_repository.dart';
import '../data/repositories/solicitud_repository.dart';
import '../viewmodels/catalog_model.dart';
import '../viewmodels/favorites_model.dart';
import '../viewmodels/login_model.dart';
import '../viewmodels/my_requests_model.dart';
import '../viewmodels/pet_detail_model.dart';
import '../viewmodels/publish_pet_model.dart';
import '../viewmodels/refuge_map_model.dart';
import '../viewmodels/registration_model.dart';
import '../viewmodels/request_model.dart';
import '../viewmodels/session_model.dart';
import '../views/catalog_view.dart';
import '../views/favorites_view.dart';
import '../views/login_view.dart';
import '../views/my_requests_view.dart';
import '../views/pet_detail_view.dart';
import '../views/publish_pet_view.dart';
import '../views/refuge_map_view.dart';
import '../views/registration_view.dart';
import '../views/request_view.dart';

GoRouter createRouter(
  SessionModel session, {
  String initialLocation = '/mascotas',
}) {
  return GoRouter(
    initialLocation: initialLocation,
    refreshListenable: session,
    redirect: (context, state) {
      final path = state.uri.path;
      final isPublic = path == '/login' || path == '/registro';
      final user = session.user;
      if (user == null) return isPublic ? null : '/login';
      if (isPublic || path == '/' || (path == '/publicar' && !user.esRefugio)) {
        return '/mascotas';
      }
      return null;
    },
    errorBuilder: (context, state) => Scaffold(
      appBar: AppBar(title: const Text('Página no encontrada')),
      body: Center(
        child: FilledButton(
          onPressed: () => context.go('/mascotas'),
          child: const Text('Ir al catálogo'),
        ),
      ),
    ),
    routes: [
      GoRoute(path: '/', redirect: (_, _) => '/mascotas'),
      GoRoute(
        path: '/login',
        builder: (context, state) => ChangeNotifierProvider(
          create: (context) => LoginModel(context.read<AuthRepository>()),
          child: const LoginView(),
        ),
      ),
      GoRoute(
        path: '/registro',
        builder: (context, state) => ChangeNotifierProvider(
          create: (context) =>
              RegistrationModel(context.read<AuthRepository>()),
          child: const RegistrationView(),
        ),
      ),
      GoRoute(
        path: '/mascotas',
        builder: (context, state) => ChangeNotifierProvider(
          create: (context) {
            final model = CatalogModel(context.read<MascotaRepository>());
            unawaited(model.load());
            return model;
          },
          child: const CatalogView(),
        ),
        routes: [
          GoRoute(
            path: ':id',
            builder: (context, state) {
              final petId = state.pathParameters['id']!;
              final userId = session.user?.uid;
              if (userId == null) return const SizedBox.shrink();
              return ChangeNotifierProvider(
                key: ValueKey((userId, petId)),
                create: (context) {
                  final model = PetDetailModel(
                    context.read<MascotaRepository>(),
                    context.read<RefugioRepository>(),
                    context.read<FavoritoRepository>(),
                    userId,
                    petId,
                  );
                  unawaited(model.load());
                  return model;
                },
                child: const PetDetailView(),
              );
            },
            routes: [
              GoRoute(
                path: 'solicitud',
                builder: (context, state) {
                  final user = session.user;
                  if (user == null) return const SizedBox.shrink();
                  final petId = state.pathParameters['id']!;
                  return ChangeNotifierProvider(
                    key: ValueKey((user.uid, petId)),
                    create: (context) => RequestModel(
                      context.read<MascotaRepository>(),
                      context.read<SolicitudRepository>(),
                      petId,
                    ),
                    child: RequestView(applicantName: user.nombreCompleto),
                  );
                },
              ),
            ],
          ),
        ],
      ),
      GoRoute(
        path: '/refugios/:id/mapa',
        builder: (context, state) {
          final refugeId = state.pathParameters['id']!;
          return ChangeNotifierProvider(
            key: ValueKey(refugeId),
            create: (context) {
              final model = RefugeMapModel(
                context.read<RefugioRepository>(),
                refugeId,
              );
              unawaited(model.load());
              return model;
            },
            child: const RefugeMapView(),
          );
        },
      ),
      GoRoute(
        path: '/favoritos',
        builder: (context, state) {
          final userId = session.user?.uid;
          if (userId == null) return const SizedBox.shrink();
          return ChangeNotifierProvider(
            key: ValueKey(userId),
            create: (context) {
              final model = FavoritesModel(
                context.read<FavoritoRepository>(),
                userId,
              );
              unawaited(model.load());
              return model;
            },
            child: const FavoritesView(),
          );
        },
      ),
      GoRoute(
        path: '/mis-solicitudes',
        builder: (context, state) => ChangeNotifierProvider(
          key: ValueKey(session.user?.uid),
          create: (context) {
            final model = MyRequestsModel(context.read<SolicitudRepository>());
            unawaited(model.load());
            return model;
          },
          child: const MyRequestsView(),
        ),
      ),
      GoRoute(
        path: '/publicar',
        builder: (context, state) {
          final user = session.user;
          if (user == null || !user.esRefugio) return const SizedBox.shrink();
          return ChangeNotifierProvider(
            key: ValueKey(user.uid),
            create: (context) => PublishPetModel(
              context.read<MascotaRepository>(),
              context.read<RefugioRepository>(),
              context.read<ImagenRepository>(),
              user,
            ),
            child: const PublishPetView(),
          );
        },
      ),
    ],
  );
}

/// Punto de integración para el arranque, con repositorios remotos o de prueba.
class RoutedRedHuellaApp extends StatefulWidget {
  const RoutedRedHuellaApp({
    super.key,
    required this.auth,
    required this.pets,
    required this.refuges,
    required this.favorites,
    required this.requests,
    required this.images,
    this.initialLocation = '/mascotas',
  });

  final AuthRepository auth;
  final MascotaRepository pets;
  final RefugioRepository refuges;
  final FavoritoRepository favorites;
  final SolicitudRepository requests;
  final ImagenRepository images;
  final String initialLocation;

  @override
  State<RoutedRedHuellaApp> createState() => _RoutedRedHuellaAppState();
}

class _RoutedRedHuellaAppState extends State<RoutedRedHuellaApp> {
  late final _session = SessionModel(widget.auth);
  late final _router = createRouter(
    _session,
    initialLocation: widget.initialLocation,
  );

  @override
  void dispose() {
    _router.dispose();
    _session.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => MultiProvider(
    providers: [
      Provider<AuthRepository>.value(value: widget.auth),
      Provider<MascotaRepository>.value(value: widget.pets),
      Provider<RefugioRepository>.value(value: widget.refuges),
      Provider<FavoritoRepository>.value(value: widget.favorites),
      Provider<SolicitudRepository>.value(value: widget.requests),
      Provider<ImagenRepository>.value(value: widget.images),
      ChangeNotifierProvider<SessionModel>.value(value: _session),
    ],
    child: MaterialApp.router(
      title: 'Red Huella',
      debugShowCheckedModeBanner: false,
      theme: temaRedHuella(),
      routerConfig: _router,
    ),
  );
}
