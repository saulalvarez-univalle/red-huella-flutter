# Red Huella Flutter

App móvil de adopción responsable de mascotas en Bolivia, construida con
Flutter a partir del sistema web
[Red Huella](https://github.com/saulalvarez-univalle/Sistemas-de-Adopciones)
(solo como referencia de producto y diseño).
Proyecto Integrador Final Flutter · Universidad Privada del Valle.

**Integrantes:** Saul Alvarez · Estefania Laredo

| Enlace | |
|---|---|
| Repositorio | https://github.com/saulalvarez-univalle/red-huella-flutter |
| Tablero Trello | https://trello.com/b/F9d17KYN/red-huella-flutter-sprint-final |
| Alcance y backlog | [docs/01_alcance_mvp.md](docs/01_alcance_mvp.md) |
| Informe | [docs/informe.md](docs/informe.md) |
| Evidencias del recorrido | [docs/evidencias/](docs/evidencias/) |
| Guion de demo y guía de defensa | [docs/guion_demo.md](docs/guion_demo.md) · [docs/guia_defensa.md](docs/guia_defensa.md) |
| Registro de uso de IA | [docs/registro_ia.md](docs/registro_ia.md) |
| Video demostrativo (5:52) | [docs/evidencias/video_demostrativo.mp4](docs/evidencias/video_demostrativo.mp4) |
| Aportes individuales y presentación | [entrega/final/](entrega/final/) |

## Funcionalidades (MVP)

1. Iniciar sesión o registrarse como adoptante (Firebase Auth).
2. Consultar mascotas de refugios verificados (Firestore).
3. Ver el detalle de la mascota y su refugio.
4. Ver el refugio en un mapa OpenStreetMap con marcador y atribución.
5. Registrar una solicitud de adopción (Firestore, estado `Pendiente`).
6. Guardar favoritos en el dispositivo (SQLite) y verlos sin conexión.
7. Ver mis solicitudes y cerrar sesión.
8. Rol refugio: publicar una mascota con foto subida a Cloudinary.

## Tecnologías

| Parte | Tecnología |
|---|---|
| App | Flutter 3.50 (Dart 3.14), MVVM con `provider` |
| Rutas | go_router (9 rutas, protegidas con `redirect`) |
| Sesión | Firebase Authentication (correo y contraseña) |
| Nube | Cloud Firestore |
| Local | SQLite con sqflite |
| Mapas | flutter_map + OpenStreetMap |
| Fotos | Cloudinary (subida *unsigned*) |

## Ejecutar contra el proyecto Firebase real

Proyecto `red-huella-flutter` (creado por Estefania Laredo; Saul es
propietario). Las claves web de Firebase son públicas por diseño: la seguridad
la dan `firestore.rules`. Se guardan en un `.env` local (excluido de git) con
`FIREBASE_API_KEY`, `FIREBASE_APP_ID`, `FIREBASE_SENDER_ID` y
`FIREBASE_PROJECT_ID`; se obtienen con
`npx firebase-tools apps:sdkconfig ANDROID --project red-huella-flutter`.

```bash
set -a; source .env; set +a
```

```bash
flutter run --dart-define=FIREBASE_API_KEY=$FIREBASE_API_KEY --dart-define=FIREBASE_APP_ID=$FIREBASE_APP_ID --dart-define=FIREBASE_SENDER_ID=$FIREBASE_SENDER_ID --dart-define=FIREBASE_PROJECT_ID=$FIREBASE_PROJECT_ID --dart-define=CLOUDINARY_CLOUD_NAME=advd7nre --dart-define=CLOUDINARY_UPLOAD_PRESET=redhuella_flutter
```

Las mismas opciones con `flutter build apk --release` generan el APK para
instalar en un celular. Reglas e índices: `npx firebase-tools deploy --only
firestore --project red-huella-flutter`. Datos de demostración en la nube:
`node tool/sembrar_nube.mjs` (la contraseña de esas cuentas va en
`CLAVE_DEMO_NUBE`, solo en el `.env` local).

## Ejecutar con los emuladores de Firebase (sin tocar la nube)

Requisitos: Flutter 3.50+, Node 20+, Java 21 y un emulador Android.

```bash
flutter pub get
```

```bash
npx firebase-tools emulators:start --only auth,firestore --project demo-redhuella-flutter
```

En otra terminal:

```bash
node tool/sembrar_demo.mjs
```

```bash
flutter run --dart-define=USAR_EMULADORES=true --dart-define=CLOUDINARY_CLOUD_NAME=advd7nre --dart-define=CLOUDINARY_UPLOAD_PRESET=redhuella_flutter
```

Cuentas sintéticas: ver [docs/qa/datos_demo.md](docs/qa/datos_demo.md).

### Configuración opcional

Todo se pasa con `--dart-define`; nada va en el repositorio.

| Variable | Uso |
|---|---|
| `USAR_EMULADORES` | `true` conecta Auth (9099) y Firestore (8085) en `10.0.2.2` |
| `FIREBASE_API_KEY`, `FIREBASE_APP_ID`, `FIREBASE_SENDER_ID`, `FIREBASE_PROJECT_ID` | Proyecto Firebase real (sin ellos se usa el proyecto de demostración) |
| `CLOUDINARY_CLOUD_NAME`, `CLOUDINARY_UPLOAD_PRESET` | Subida de fotos (demo: `advd7nre` y `redhuella_flutter`). Sin ellos, publicar muestra "La subida de imágenes a Cloudinary no está configurada." |

## Pruebas

```bash
flutter analyze
```

```bash
flutter test
```

```bash
node test/remote/reglas_firestore_test.mjs
```

Resultado al 10/12/2026: análisis sin problemas, 26/26 pruebas Flutter y
24/24 pruebas de reglas de Firestore (con los emuladores encendidos).

## Estructura

```
lib/app/                Rutas (go_router) e inyección de dependencias
lib/core/               Tema y errores
lib/models/             Modelos de datos
lib/data/repositories/  Contratos (Repository)
lib/data/remote/        Firebase y Cloudinary
lib/data/local/         SQLite
lib/viewmodels/         ViewModels (ChangeNotifier)
lib/views/              Pantallas (View)
lib/widgets/            Piezas reutilizables (mapa, foto, estados)
tool/                   Semillas de datos sintéticos (emuladores y nube)
docs/                   Alcance, informe, pruebas, evidencias y registro de IA
entrega/                Material para la entrega en Teams
```

## Estado y pendientes

- **Firebase:** proyecto real `red-huella-flutter` activo desde el 07/12
  (Auth con correo/contraseña, Firestore en `nam5`, reglas e índices
  desplegados, app Android registrada). Probado desde la app: inicio de
  sesión, catálogo y solicitud escrita en la nube (capturas 19 y 20). Los
  emuladores se mantienen para las pruebas de reglas.
- **Cloudinary:** preset *unsigned* exclusivo `redhuella_flutter` con carpeta propia, probado desde la app el 06/12. El plan gratuito permite un solo entorno, así que comparte la cuenta `advd7nre` con otro proyecto del integrador (no con Red Huella web).
- **Revisión de UX de Estefania:** sus 3 observaciones se aplicaron (recuperar contraseña, botón a "Mis solicitudes" tras un duplicado, listas vacías con indicación).
- **Pruebas en celular:** Estefania ejecutó los 3 casos desde el APK y pasaron ([resultados](docs/qa/resultados_estefania.md)).
- **Próximos pasos:** que el refugio responda solicitudes desde la app, notificaciones y seguimiento después de la adopción.

## Seguridad

El repositorio no contiene contraseñas reales, tokens ni el API Secret de
Cloudinary. La contraseña de `tool/sembrar_demo.mjs` solo existe en los
emuladores locales; la de las cuentas de demostración en la nube vive solo en
el `.env` local, fuera del repositorio. La semilla de la nube usa la sesión de
firebase-tools del propietario, sin cuentas de servicio ni llaves privadas. El tráfico HTTP sin cifrar se permite solo en debug y
solo hacia los emuladores.
