import 'package:material_ui/material_ui.dart';

import 'app/router.dart';
import 'core/app_exception.dart';
import 'core/tema.dart';
import 'data/local/base_local.dart';
import 'data/local/favorito_repository_sqlite.dart';
import 'data/remote/auth_repository_firebase.dart';
import 'data/remote/firebase_config.dart';
import 'data/remote/imagen_repository_cloudinary.dart';
import 'data/remote/mascota_repository_firebase.dart';
import 'data/remote/refugio_repository_firebase.dart';
import 'data/remote/solicitud_repository_firebase.dart';

/// Arranque de Red Huella Flutter: inicializa Firebase (o los emuladores con
/// `--dart-define=USAR_EMULADORES=true`) y entrega a la app los repositorios
/// concretos. Las vistas solo conocen los contratos (MVVM).
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    await FirebaseConfig.inicializar();
  } on AppException catch (error) {
    runApp(ErrorDeArranque(mensaje: error.mensaje));
    return;
  }
  runApp(
    RoutedRedHuellaApp(
      auth: AuthRepositoryFirebase(),
      pets: MascotaRepositoryFirebase(),
      refuges: RefugioRepositoryFirebase(),
      favorites: SqliteFavoriteRepository(LocalDatabase()),
      requests: SolicitudRepositoryFirebase(),
      images: ImagenRepositoryCloudinary(),
    ),
  );
}

/// Pantalla mínima cuando Firebase no se pudo inicializar: mensaje claro en
/// lugar de una pantalla en blanco.
class ErrorDeArranque extends StatelessWidget {
  const ErrorDeArranque({super.key, required this.mensaje});

  final String mensaje;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Red Huella',
      debugShowCheckedModeBanner: false,
      theme: temaRedHuella(),
      home: Scaffold(
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.cloud_off,
                  size: 64,
                  color: ColoresRedHuella.primario,
                ),
                const SizedBox(height: 16),
                Text(mensaje, textAlign: TextAlign.center),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
