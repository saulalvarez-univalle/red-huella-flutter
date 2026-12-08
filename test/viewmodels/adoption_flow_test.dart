import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:red_huella/app/router.dart';
import 'package:red_huella/data/fakes/demo_repositories.dart';
import 'package:red_huella/models/mascota.dart';
import 'package:red_huella/models/solicitud_adopcion.dart';
import 'package:red_huella/models/usuario.dart';
import 'package:red_huella/viewmodels/catalog_model.dart';
import 'package:red_huella/viewmodels/favorites_model.dart';
import 'package:red_huella/viewmodels/login_model.dart';
import 'package:red_huella/viewmodels/my_requests_model.dart';
import 'package:red_huella/viewmodels/pet_detail_model.dart';
import 'package:red_huella/viewmodels/publish_pet_model.dart';
import 'package:red_huella/viewmodels/registration_model.dart';
import 'package:red_huella/viewmodels/request_model.dart';
import 'package:red_huella/viewmodels/session_model.dart';
import 'package:red_huella/views/catalog_view.dart';
import 'package:red_huella/views/login_view.dart';
import 'package:red_huella/views/publish_pet_view.dart';
import 'package:red_huella/widgets/mapa_refugio.dart';

void main() {
  late FakeAuthRepository auth;
  late FakeRefugioRepository refuges;
  late FakeMascotaRepository pets;
  late FakeFavoriteRepository favorites;
  late FakeSolicitudRepository requests;
  final images = FakeImagenRepository();

  setUp(() {
    auth = FakeAuthRepository();
    refuges = FakeRefugioRepository();
    pets = FakeMascotaRepository(refuges, auth);
    favorites = FakeFavoriteRepository();
    requests = FakeSolicitudRepository(auth, pets);
  });
  tearDown(() => auth.close());

  test('Expone el error de inicio, registra y actualiza la sesión', () async {
    final session = SessionModel(auth);
    final login = LoginModel(auth);
    final registration = RegistrationModel(auth);
    addTearDown(session.dispose);
    addTearDown(login.dispose);
    addTearDown(registration.dispose);

    final attempt = login.submit('adoptante@redhuella.test', 'incorrecta');
    expect(login.loading, isTrue);
    expect(await attempt, isFalse);
    expect(login.error, 'El correo o la contraseña son incorrectos.');
    expect(login.loading, isFalse);

    expect(
      await registration.submit('Ana', 'ana@redhuella.test', 'clave123'),
      isTrue,
    );
    await Future<void>.delayed(Duration.zero);
    expect(session.user?.rol, Usuario.rolAdoptante);
    expect(await session.signOut(), isTrue);
    await Future<void>.delayed(Duration.zero);
    expect(session.user, isNull);
    expect(await login.submit('ana@redhuella.test', 'clave123'), isTrue);
    expect(login.error, isNull);
    await Future<void>.delayed(Duration.zero);
    expect(session.user?.uid, login.user?.uid);
  });

  test(
    'Carga el catálogo, guarda un favorito y lo quita desde la lista',
    () async {
      final catalog = CatalogModel(pets);
      final detail = PetDetailModel(
        pets,
        refuges,
        favorites,
        'adopter',
        'pet-1',
      );
      final list = FavoritesModel(favorites, 'adopter');
      addTearDown(catalog.dispose);
      addTearDown(detail.dispose);
      addTearDown(list.dispose);

      expect(await catalog.load(), isTrue);
      expect(catalog.pets, hasLength(6));
      expect(catalog.pets.map((pet) => pet.albergueId).toSet(), hasLength(3));
      expect(await detail.load(), isTrue);
      expect(detail.favorite, isFalse);
      expect(await detail.toggleFavorite(), isTrue);
      expect(detail.favorite, isTrue);
      expect(await list.load(), isTrue);
      expect(list.favorites.single.refugioNombre, detail.refuge?.nombreRefugio);
      expect(await list.remove('pet-1'), isTrue);
      expect(list.favorites, isEmpty);
      expect(await favorites.esFavorito('adopter', 'pet-1'), isFalse);
    },
  );

  test('Pide el correo de recuperación de contraseña', () async {
    final login = LoginModel(auth);
    addTearDown(login.dispose);

    expect(await login.resetPassword(' Adoptante@RedHuella.test '), isTrue);
    expect(login.error, isNull);
    expect(auth.recuperaciones, ['adoptante@redhuella.test']);
  });

  test('Envía una solicitud pendiente y comunica un duplicado', () async {
    await auth.iniciarSesion(
      email: 'adoptante@redhuella.test',
      password: 'demo123',
    );
    final request = RequestModel(pets, requests, 'pet-1');
    final list = MyRequestsModel(requests);
    addTearDown(request.dispose);
    addTearDown(list.dispose);
    const data = DatosSolicitante(
      nombre: 'Ana Demo',
      telefono: '70000000',
      tipoVivienda: 'Casa',
      motivacion: 'Puedo ofrecerle un hogar responsable.',
    );

    expect(await request.submit(data), isTrue);
    expect(await request.submit(data), isFalse);
    expect(request.error, 'Ya tienes una solicitud activa para esta mascota.');
    expect(request.duplicate, isTrue, reason: 'la vista ofrece ir a Mis solicitudes');
    expect(await list.load(), isTrue);
    expect(list.requests.single.estado, 'Pendiente');
    expect(list.requests.single.id, request.requestId);
  });

  test(
    'El refugio publica con foto y la mascota aparece en el catálogo',
    () async {
      final shelter = await auth.iniciarSesion(
        email: 'refugio@redhuella.test',
        password: 'demo123',
      );
      final publication = PublishPetModel(pets, refuges, images, shelter);
      addTearDown(publication.dispose);
      const draft = NuevaMascota(
        nombre: 'Peca',
        especie: 'Perro',
        raza: 'Mestiza',
        edadAproximada: 1,
        sexo: 'Hembra',
        tamano: 'Pequeño',
        descripcion: 'Busca hogar.',
        fotoUrl: '',
      );

      expect(await publication.submit(draft), isFalse);
      expect(publication.error, 'Elige una foto para publicar.');
      publication.photo = XFile('/tmp/peca.jpg');
      expect(await publication.submit(draft), isTrue);
      final published = (await pets.listarDisponibles()).last;
      expect(published.id, publication.petId);
      expect(published.fotoPrincipal, 'file:///tmp/peca.jpg');
      expect(published.albergueId, 'refuge-1');
    },
  );

  testWidgets(
    'Protege rutas y permite recorrer el catálogo, detalle, mapa y favoritos',
    (tester) async {
      await tester.pumpWidget(
        RoutedRedHuellaApp(
          auth: auth,
          pets: pets,
          refuges: refuges,
          favorites: favorites,
          requests: requests,
          images: images,
          initialLocation: '/favoritos',
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byType(LoginView), findsOneWidget);

      await tester.enterText(
        find.byType(TextFormField).at(0),
        'adoptante@redhuella.test',
      );
      await tester.enterText(find.byType(TextFormField).at(1), 'demo123');
      await tester.tap(find.text('Ingresar'));
      await tester.pumpAndSettle();
      expect(find.byType(CatalogView), findsOneWidget);
      final router = GoRouter.of(tester.element(find.byType(CatalogView)));
      router.go('/publicar');
      await tester.pumpAndSettle();
      expect(find.byType(PublishPetView), findsNothing);
      expect(find.byType(CatalogView), findsOneWidget);

      await tester.tap(find.text('Luna'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Guardar en favoritos'));
      await tester.pumpAndSettle();
      expect(find.text('Quitar de favoritos'), findsOneWidget);

      await tester.tap(find.text('Ver ubicación'));
      await tester.pumpAndSettle();
      expect(find.byType(MapaRefugio), findsOneWidget);
      expect(find.text(MapaRefugio.textoAtribucionOsm), findsWidgets);

      router.go('/favoritos');
      await tester.pumpAndSettle();
      expect(find.text('Luna'), findsOneWidget);
      await auth.cerrarSesion();
      await tester.pumpAndSettle();
      expect(find.byType(LoginView), findsOneWidget);

      await auth.iniciarSesion(
        email: 'refugio@redhuella.test',
        password: 'demo123',
      );
      await tester.pumpAndSettle();
      router.go('/publicar');
      await tester.pumpAndSettle();
      expect(find.byType(PublishPetView), findsOneWidget);
    },
  );
}
