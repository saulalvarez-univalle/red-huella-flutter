# Devolución de trabajo — Gemini (Antigravity)

- **Rama:** `feature/firebase-mapa-cloudinary` (sin push ni merge)
- **Carpeta de trabajo:** `~/development/proyectos/rh-gemini`
- **Encargo seguido:** `docs/delegaciones/gemini_firebase_mapa_cloudinary.md`

---

## 1. Archivos creados

### Capa remota (Firebase y Cloudinary)
- `lib/data/remote/firebase_config.dart`
- `lib/data/remote/auth_repository_firebase.dart`
- `lib/data/remote/refugio_repository_firebase.dart`
- `lib/data/remote/mascota_repository_firebase.dart`
- `lib/data/remote/solicitud_repository_firebase.dart`
- `lib/data/remote/imagen_repository_cloudinary.dart`

### Widget de mapa OSM
- `lib/widgets/mapa_refugio.dart`

### Configuración Firebase, reglas y datos sintéticos
- `firebase.json`
- `.firebaserc`
- `firestore.rules`
- `firestore.indexes.json`
- `tool/sembrar_demo.mjs`
- `docs/qa/datos_demo.md`

### Pruebas y QA
- `test/remote/errores_firebase_test.dart`
- `test/remote/imagen_repository_cloudinary_test.dart`
- `test/remote/mapa_refugio_test.dart`
- `test/remote/reglas_firestore_test.mjs`
- `docs/qa/plan_pruebas.md`

### Devolución
- `docs/delegaciones/devolucion_gemini.md`

> No se tocó ninguno de los archivos restringidos (`lib/main.dart`,
> `pubspec.yaml`, `lib/models/**`, `lib/data/repositories/**`, `lib/views/**`,
> `lib/viewmodels/**`, `lib/app/**`, `lib/data/local/**`, `android/`, `ios/`).
> Tampoco se utilizó ni modificó ningún proyecto real de Firebase ni se incluyó
> ningún secreto en el repositorio.

---

## 2. Commits en `feature/firebase-mapa-cloudinary`

| Hash | Mensaje |
|---|---|
| `59dab21` | `feat(firebase): agrega configuración de emuladores y repositorios remotos` |
| `aa40188` | `feat(cloudinary): implementa subida unsigned de imágenes sin secretos` |
| `5395b49` | `feat(mapa): agrega widget MapaRefugio con OSM y atribución visible` |
| `999dda1` | `feat(emuladores): agrega reglas de Firestore, configuración y semilla demo` |
| `e6416d4` | `test(qa): agrega pruebas unitarias, pruebas de reglas y plan funcional` |

*(Este archivo `docs/delegaciones/devolucion_gemini.md` se registra en un commit adicional de cierre sobre la misma rama.)*

---

## 3. Verificación (`flutter analyze` y `flutter test`)

### `flutter analyze`
```text
Analyzing rh-gemini...
No issues found! (ran in 1.8s)
```

### `flutter test`
```text
00:00 +17: All tests passed!
```
Desglose de pruebas ejecutadas (17 en total):
- `test/remote/errores_firebase_test.dart`: 8 pruebas (configuración demo, traducción de `FirebaseAuthException`, `FirebaseException`, errores de red y `AppException`).
- `test/remote/imagen_repository_cloudinary_test.dart`: 7 pruebas (armado de `http.MultipartRequest` sin red, sin secretos, subida exitosa con progreso, errores JSON, falta de `secure_url`, fallo de red y validaciones locales).
- `test/remote/mapa_refugio_test.dart`: 1 prueba de widget (marcador, `TileLayer` OSM con `bo.edu.univalle.red_huella`, `RichAttributionWidget` con `© OpenStreetMap contributors` visible y ausencia de coordenadas numéricas en texto).
- `test/widget_test.dart`: 1 prueba existente en verde.

---

## 4. Resultado de las pruebas de reglas de Firestore

Se ejecutaron contra los emuladores reales de Firebase (`Auth` + `Firestore`) usando el JBR de Android Studio (`JAVA_HOME="/Applications/Android Studio.app/Contents/jbr/Contents/Home"`) y el proyecto `demo-redhuella-flutter`:

```text
Resumen: 24/24 pruebas de reglas aprobadas.
```

Cobertura verificada en `test/remote/reglas_firestore_test.mjs`:
- **Sin sesión (3/3):** lectura de `albergues`, `mascotas` y `users/{uid}` denegadas.
- **Colección `users` (6/6):** alta cliente permitida solo con `rol == "Adoptante"` y `estadoCuenta == "Activo"`; bloqueo de registro como `Albergue/Refugio` o `Admin`; lectura solo del propio perfil y bloqueo de escalado de rol.
- **Lectura con sesión y publicación de mascotas (6/6):** lectura de `albergues` y `mascotas` permitida con sesión; publicación permitida solo al dueño de un refugio `Verificado` y activo; bloqueada para adoptantes, refugios ajenos o refugios en estado `Pendiente_Verificacion`.
- **Solicitudes de adopción (9/9):** creación permitida solo al adoptante activo a su nombre, en estado `Pendiente`, sobre mascota `Disponible` y con el `albergueId` real de la mascota; bloqueada para estados alterados, `albergueId` inconsistente, suplantación de usuario o mascotas no disponibles; listado permitido únicamente filtrando por el propio `adoptanteUserId` y bloqueado sin filtro o hacia otro adoptante.

*Nota operativa de ejecución:* el puerto `8085` ya estaba ocupado en la máquina local al momento de ejecutar `firebase emulators:exec`, por lo que las pruebas automatizadas corrieron con un archivo de configuración temporal en puertos alternos (`9199`/`8185`), manteniendo intactos los puertos `9099` y `8085` en `firebase.json` y por defecto en `tool/sembrar_demo.mjs`.

---

## 5. Decisiones tomadas

1. **Conversión de `Timestamp` sin tocar `lib/models/**`:** `Mascota.fromMap` comprueba `m['fechaRegistro'] is DateTime`, mientras Cloud Firestore devuelve `Timestamp`. En `MascotaRepositoryFirebase` se normaliza `Timestamp` a `DateTime` antes de llamar a `Mascota.fromMap`, preservando intactos los modelos.
2. **Traducción centralizada de errores:** `traducirErrorFirebase` vive en `lib/data/remote/firebase_config.dart` para cumplir estrictamente la lista de archivos asignados y compartir el mapeo en español entre los cuatro repositorios Firebase.
3. **Progreso de subida en Cloudinary:** se subclasificó `http.MultipartRequest` (`_MultipartRequestConProgreso`) para informar avance de bytes `0.0..1.0` a `alProgresar` sin perder la compatibilidad directa con `http.MultipartRequest`.
4. **Atribución visible en `MapaRefugio` con `flutter_map 8.4.0`:** en `flutter_map 8.4.0`, `RichAttributionWidget` y `TextSourceAttribution` están marcados como `@Deprecated` (reemplazados por `ExpandableAttributionLayer`), y `TextSourceAttribution` queda oculto en el popup hasta tocar `(i)`. Se conservó `RichAttributionWidget` conforme al encargo (anotado con `// ignore: deprecated_member_use`) y se combinó `LogoSourceAttribution` (etiqueta permanente `© OpenStreetMap contributors`) con `TextSourceAttribution('OpenStreetMap contributors')` para garantizar visibilidad inmediata sin timers pendientes y sin duplicar el símbolo `©`.
5. **Semilla en Node.js sin dependencias:** `tool/sembrar_demo.mjs` usa únicamente `fetch` nativo de Node (sin `package.json` ni `node_modules`) y acepta las variables opcionales `AUTH_EMULATOR_PORT` y `FIRESTORE_EMULATOR_PORT` (por defecto `9099` y `8085`).

---

## 6. Pendientes para integración

- **Arranque e inyección en `lib/main.dart` (integración):** llamar a `WidgetsFlutterBinding.ensureInitialized()` y `await FirebaseConfig.inicializar()` cuando se compile con Firebase/emuladores (`--dart-define=USAR_EMULADORES=true`), e inyectar `AuthRepositoryFirebase`, `MascotaRepositoryFirebase`, `RefugioRepositoryFirebase`, `SolicitudRepositoryFirebase` e `ImagenRepositoryCloudinary` vía `provider`.
- **Integración de `MapaRefugio` en la vista `/refugios/:id/mapa`:** reemplazar el `Placeholder` de la rama de vistas/MVVM por `MapaRefugio(refugio: refugio)`.
- **Permiso de internet / tráfico cleartext en Android para emuladores locales:** verificar al integrar `android/` que el emulador Android permita tráfico HTTP hacia `10.0.2.2` en compilaciones debug (`android:usesCleartextTraffic="true"` o `network_security_config`) para hablar con Auth `9099` y Firestore `8085`.
- **Ejecución manual de `docs/qa/plan_pruebas.md`:** completar las secciones de **Resultado real**, **Estado** y **Evidencia** una vez integradas ambas ramas.
- **Proyecto real de Firebase (opcional si se libera cuota):** si más adelante se crea un proyecto de demostración en la nube, basta con desplegar `firestore.rules` + `firestore.indexes.json` y compilar pasando `--dart-define=FIREBASE_API_KEY=...`, `FIREBASE_APP_ID=...`, `FIREBASE_SENDER_ID=...`, `FIREBASE_PROJECT_ID=...` (sin `USAR_EMULADORES=true`).
