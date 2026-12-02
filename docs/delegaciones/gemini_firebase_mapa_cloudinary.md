# Encargo a Gemini (Antigravity) — Firebase, mapa OSM, Cloudinary y QA

- **Repositorio:** red-huella-flutter (Flutter 3.50, Dart 3.14)
- **Carpeta de trabajo:** `~/development/proyectos/rh-gemini` (worktree)
- **Rama:** `feature/firebase-mapa-cloudinary` (creada desde `main`, commit 01894ac)
- **Coordinador e integrador:** Claude Code (cuenta de Saul Alvarez)

## Contexto
Lee primero `docs/01_alcance_mvp.md`, `lib/models/`, `lib/data/repositories/`
y `lib/core/`. Referencia de reglas de negocio: el sistema web en
`~/Claude/Adopción de Mascotas/proyecto-mari` (solo lectura: `firestore.rules`,
`docs/Base_de_datos.md`, `src/services/imagenService.js`). Todo en español.

**Bloqueo conocido:** la cuenta no puede crear otro proyecto de Firebase
(cuota). Mientras tanto se trabaja con los **emuladores** (Auth 9099,
Firestore 8085) y el id de proyecto `demo-redhuella-flutter`. No uses ni
modifiques ningún proyecto real de Firebase de la cuenta.

## Archivos que te corresponden (solo estos)
- `lib/data/remote/firebase_config.dart`: inicializa Firebase con
  `FirebaseOptions` leídas de `--dart-define` (`FIREBASE_API_KEY`,
  `FIREBASE_APP_ID`, `FIREBASE_SENDER_ID`, `FIREBASE_PROJECT_ID`) con valores
  por defecto del proyecto demo de emuladores; con `USAR_EMULADORES=true`
  conecta Auth y Firestore a `10.0.2.2` (emulador Android).
- `lib/data/remote/*_repository_firebase.dart`: implementan
  `AuthRepository`, `MascotaRepository`, `RefugioRepository` y
  `SolicitudRepository`. Traducen `FirebaseAuthException`,
  `FirebaseException` y errores de red a `AppException` con mensajes en
  español (credenciales incorrectas, correo ya registrado, sin conexión,
  permiso denegado). Un solo `where()` por consulta y filtros en memoria.
  Visibilidad: refugio `Verificado` y `activo != false`.
- `lib/data/remote/imagen_repository_cloudinary.dart`: implementa
  `ImagenRepository` con `http.MultipartRequest` a
  `https://api.cloudinary.com/v1_1/<cloud>/image/upload`, preset unsigned,
  carpeta `redhuella-flutter-demo`. `CLOUDINARY_CLOUD_NAME` y
  `CLOUDINARY_UPLOAD_PRESET` por `--dart-define` (valores por defecto
  `advd7nre` y `vitrina_unsigned`, públicos). Nunca un API Secret.
- `lib/widgets/mapa_refugio.dart`: `MapaRefugio({required Refugio refugio})`
  con flutter_map, capa de teselas OSM con `userAgentPackageName:
  'bo.edu.univalle.red_huella'`, un `Marker` en el refugio y
  `RichAttributionWidget` con "© OpenStreetMap contributors" visible. Sin
  mostrar coordenadas en texto.
- `firebase.json`, `.firebaserc`, `firestore.rules`, `firestore.indexes.json`
  en la raíz: emuladores Auth 9099 y Firestore 8085; reglas para el alcance
  (lectura con sesión; solicitudes solo del propio adoptante, `Pendiente` y
  con el `albergueId` de la mascota; cada adoptante lee las suyas; solo el
  dueño de un refugio `Verificado` publica mascotas; `users` solo con rol
  `Adoptante` desde el cliente).
- `tool/sembrar_demo.dart` (script Dart) o `tool/sembrar_demo.mjs`: crea en
  los emuladores 1 adoptante y 1 refugio `@redhuella.test`, 3 refugios
  verificados en Cochabamba, La Paz y Santa Cruz y 6 mascotas con fotos
  públicas de ejemplo. Contraseñas de prueba solo en ese script y en
  `docs/qa/datos_demo.md`.
- `test/remote/**`: pruebas unitarias de la traducción de errores y del
  armado de la petición a Cloudinary (sin red).
- `docs/qa/plan_pruebas.md`: recorrido completo y 3 casos (correcto,
  credenciales incorrectas, solicitud con formulario inválido o duplicada) con
  pasos, datos y resultado esperado; el resultado real queda en blanco para
  ejecutarlo después.

## No toques
`lib/main.dart`, `pubspec.yaml`, `lib/models/**`,
`lib/data/repositories/**`, `lib/views/**`, `lib/viewmodels/**`,
`lib/app/**`, `lib/data/local/**`, `android/`, `ios/`. Si necesitas un
paquete o un cambio de contrato, anótalo en la devolución.

## Criterios de aceptación
1. `flutter analyze` sin problemas y `flutter test` en verde.
2. Reglas probadas contra el emulador si Java está disponible
   (`JAVA_HOME` de Android Studio).
3. Ningún secreto en el repositorio.
4. Commits pequeños en español en la rama, con la línea
   `Co-Authored-By: Gemini <noreply@google.com>`. No hagas push ni merge.

## Formato de devolución
Al terminar, escribe `docs/delegaciones/devolucion_gemini.md` con: archivos,
commits (hash y mensaje), salida resumida de `flutter analyze` y
`flutter test`, resultado de las pruebas de reglas, decisiones y pendientes.
