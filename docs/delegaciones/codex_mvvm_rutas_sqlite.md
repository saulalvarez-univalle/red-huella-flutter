# Encargo a Codex — MVVM, go_router y SQLite

- **Repositorio:** red-huella-flutter (Flutter 3.50, Dart 3.14)
- **Carpeta de trabajo:** `~/development/proyectos/rh-codex` (worktree)
- **Rama:** `feature/mvvm-rutas-sqlite` (creada desde `main`, commit 01894ac)
- **Coordinador e integrador:** Claude Code (cuenta de Saul Alvarez)

## Contexto
Lee primero `docs/01_alcance_mvp.md`, `lib/models/`, `lib/data/repositories/`
y `lib/core/`. El tema de Material se importa con
`package:material_ui/material_ui.dart` (así lo genera Flutter 3.50). Todo el
texto visible y los comentarios, en español.

## Archivos que te corresponden (solo estos)
- `lib/app/router.dart`: go_router con las rutas de la sección 4 del alcance y
  `redirect` que manda a `/login` sin sesión y bloquea `/publicar` a quien no
  tenga rol `Albergue/Refugio`. Usa `refreshListenable` con el ViewModel de
  sesión.
- `lib/viewmodels/**`: un `ChangeNotifier` por pantalla (sesion, login,
  registro, catalogo, detalle_mascota, solicitud, favoritos, mis_solicitudes,
  publicar_mascota). Estados: cargando, error (mensaje de `AppException`),
  datos. Async/await en todo.
- `lib/views/**`: las 9 pantallas. Formularios con `Form` y validadores
  (correo válido, contraseña ≥ 6, teléfono boliviano de 8 dígitos que empieza
  con 6 o 7, motivación ≥ 20 caracteres, campos obligatorios). Indicadores de
  carga y `SnackBar` con errores comprensibles. En `/refugios/:id/mapa` deja un
  espacio para el widget `MapaRefugio` (lo hace otra rama; usa un
  `Placeholder` con el comentario `// TODO integrar MapaRefugio`).
- `lib/widgets/**` excepto `lib/widgets/mapa_refugio.dart`.
- `lib/data/local/**`: `base_local.dart` (sqflite, base `red_huella.db`,
  tabla `favoritos` con PK compuesta `(user_id, mascota_id)`, versión 1 con
  `onCreate`) y `favorito_repository_sqlite.dart` que implementa
  `FavoritoRepository`.
- `lib/data/fakes/**`: implementaciones en memoria de los contratos de
  repositorio con 3 refugios y 6 mascotas sintéticos, para probar la app sin
  Firebase.
- `test/viewmodels/**` y `test/local/**`: pruebas de ViewModels con fakes y
  del repositorio SQLite con `sqflite_common_ffi` (ya está en dev_dependencies).

## No toques
`lib/main.dart`, `pubspec.yaml`, `lib/models/**`, `lib/data/repositories/**`,
`lib/data/remote/**`, `lib/widgets/mapa_refugio.dart`, `android/`, `ios/`,
reglas de Firebase. Si necesitas cambiar un contrato o agregar un paquete,
no lo hagas: anótalo en la devolución.

## Criterios de aceptación
1. `flutter analyze` sin problemas y `flutter test` en verde.
2. Ninguna vista importa `cloud_firestore`, `firebase_auth` ni `sqflite`.
3. Al menos 4 pantallas navegables con go_router y protección por sesión.
4. Favoritos persisten en SQLite (prueba con ffi que inserta, lista y borra).
5. Commits pequeños en español en la rama, con la línea
   `Co-Authored-By: Codex <noreply@openai.com>`. No hagas push ni merge.

## Formato de devolución
Al terminar, escribe `docs/delegaciones/devolucion_codex.md` con: lista de
archivos, commits (hash y mensaje), salida resumida de `flutter analyze` y
`flutter test`, decisiones tomadas y pendientes o cambios de contrato pedidos.
