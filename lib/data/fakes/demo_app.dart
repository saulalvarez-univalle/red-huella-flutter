import 'package:material_ui/material_ui.dart';

import '../../app/router.dart';
import '../local/base_local.dart';
import '../local/favorito_repository_sqlite.dart';
import 'demo_repositories.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  final auth = FakeAuthRepository();
  final refuges = FakeRefugioRepository();
  final pets = FakeMascotaRepository(refuges, auth);
  runApp(
    RoutedRedHuellaApp(
      auth: auth,
      pets: pets,
      refuges: refuges,
      favorites: SqliteFavoriteRepository(LocalDatabase()),
      requests: FakeSolicitudRepository(auth, pets),
      images: FakeImagenRepository(),
    ),
  );
}
