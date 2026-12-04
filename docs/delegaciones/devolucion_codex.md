# Devolución de Codex — MVVM, rutas y SQLite

Rama `feature/mvvm-rutas-sqlite`.

## Archivos entregados

- `docs/delegaciones/devolucion_codex.md`
- `lib/app/router.dart`
- `lib/data/fakes/demo_app.dart`
- `lib/data/fakes/demo_repositories.dart`
- `lib/data/local/base_local.dart`
- `lib/data/local/favorito_repository_sqlite.dart`
- `lib/viewmodels/catalog_model.dart`
- `lib/viewmodels/favorites_model.dart`
- `lib/viewmodels/login_model.dart`
- `lib/viewmodels/my_requests_model.dart`
- `lib/viewmodels/pet_detail_model.dart`
- `lib/viewmodels/publish_pet_model.dart`
- `lib/viewmodels/registration_model.dart`
- `lib/viewmodels/request_model.dart`
- `lib/viewmodels/screen_model.dart`
- `lib/viewmodels/session_model.dart`
- `lib/views/catalog_view.dart`
- `lib/views/favorites_view.dart`
- `lib/views/login_view.dart`
- `lib/views/my_requests_view.dart`
- `lib/views/pet_detail_view.dart`
- `lib/views/publish_pet_view.dart`
- `lib/views/refuge_map_view.dart`
- `lib/views/registration_view.dart`
- `lib/views/request_view.dart`
- `lib/widgets/form_fields.dart`
- `lib/widgets/pet_photo.dart`
- `lib/widgets/screen_state.dart`
- `test/local/favorite_repository_test.dart`
- `test/viewmodels/adoption_flow_test.dart`

## Commits

No se crearon commits. Git devolvió `Operation not permitted` al intentar crear `worktrees/rh-codex/index.lock` desde `git add`. El último commit de la rama continúa siendo `8f4ff10` — `docs: encargos de trabajo para Codex y Gemini`. Los archivos nuevos quedaron en el árbol de trabajo. No se hizo push ni merge.

El tráiler solicitado para los commits pendientes es `Co-Authored-By: Codex <noreply@openai.com>`.

## Verificación

- `flutter analyze --no-pub` en el worktree terminó con `No issues found!`.
- `flutter test --no-pub` en el worktree se detuvo antes de cargar las pruebas. El hook de `sqlite3` intentó descargar una biblioteca nativa desde GitHub. En una copia temporal con SQLite del sistema, el modo de pruebas estándar también se detuvo porque el entorno bloqueó el socket de `127.0.0.1`.
- `flutter test --no-pub --reporter expanded --experimental-faster-testing` en la copia temporal terminó con `+7: All tests passed!`, usando el hook `sqlite3.source: system` en el pubspec temporal. Pasaron la prueba existente de arranque, cuatro pruebas de ViewModels, una de navegación y una de persistencia SQLite con FFI. La prueba de navegación cubre el acceso sin sesión, los permisos de publicación, el recorrido de catálogo a detalle, mapa y favoritos, y la vuelta a inicio de sesión.
- El formato Dart quedó validado y las vistas están libres de importaciones directas de `cloud_firestore`, `firebase_auth` y `sqflite`.

## Decisiones tomadas

- `RoutedRedHuellaApp` recibe los seis contratos y los inyecta con Provider. La sesión alimenta `refreshListenable`. Una ruta protegida sin sesión redirige a `/login`, y `/publicar` exige el rol `Albergue/Refugio`.
- La demo usa tres refugios, seis mascotas y repositorios en memoria para autenticación, catálogo, solicitudes e imágenes. Los favoritos de la demo usan SQLite. El arranque alternativo es `flutter run --no-pub -t lib/data/fakes/demo_app.dart` en un dispositivo compatible. Las cuentas de demo son `adoptante@redhuella.test` y `refugio@redhuella.test`, ambas con contraseña `demo123`. La imagen de la demo se conserva como URL de archivo local durante la sesión.
- SQLite guarda una copia de los datos de cada favorito para listar sin conexión, con clave primaria compuesta por usuario y mascota. La prueba cierra y reabre la base y comprueba que el borrado afecta solo al usuario correspondiente.
- La ruta de mapa recibe el ID del refugio y contiene el `Placeholder` con el TODO acordado. La publicación selecciona una foto de la galería y llama al contrato de imágenes antes de guardar la mascota.

## Pendientes o cambios de contrato pedidos

- Queda pendiente registrar los commits en un entorno con permiso para escribir el índice de este worktree.
- La integración final debe conectar `RoutedRedHuellaApp` al arranque principal con los repositorios remotos e incorporar `MapaRefugio` en su ruta. La demo y las pruebas se ejecutan sin Firebase.
- No se solicitaron cambios de contrato ni dependencias nuevas.
