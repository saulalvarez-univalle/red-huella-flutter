# Guía de defensa

Preguntas probables y dónde está la respuesta en el código. Cada integrante
debe poder abrir el archivo y explicarlo con sus palabras.

## Saul Alvarez — arquitectura e integración

| Pregunta | Respuesta corta | Archivo |
|---|---|---|
| ¿Cómo aplican MVVM? | La vista observa un `ChangeNotifier`; el ViewModel llama a contratos de repositorio; `main.dart` inyecta las implementaciones | `lib/main.dart`, `lib/viewmodels/screen_model.dart` |
| ¿Cómo protegen las rutas? | `redirect` de go_router: sin sesión → `/login`; `/publicar` solo para el rol refugio; `refreshListenable` reacciona al cambio de sesión | `lib/app/router.dart` |
| ¿Dónde se escribe en Firestore? | `SolicitudRepositoryFirebase.crear` y `MascotaRepositoryFirebase.publicar` | `lib/data/remote/` |
| ¿Qué impide que alguien cree solicitudes ajenas? | Las reglas: `adoptanteUserId == request.auth.uid`, estado `Pendiente`, `albergueId` igual al de la mascota | `firestore.rules` |
| ¿Dónde está la base de datos? | Proyecto Firebase real `red-huella-flutter` (lo creó Estefania; Saul es propietario). Los emuladores se usan para probar reglas sin tocar datos reales; el entorno cambia solo con `--dart-define` | `lib/data/remote/firebase_config.dart`, `firestore.rules` |
| ¿Cómo evitan exponer secretos en Cloudinary? | Subida *unsigned*: solo `cloud_name` y `upload_preset` (públicos); el API Secret no existe en la app | `lib/data/remote/imagen_repository_cloudinary.dart` |
| ¿Qué falló al probar en Android? | HTTP sin cifrar bloqueado hacia el emulador y falta del permiso `INTERNET`; se corrigió solo en debug | `android/app/src/debug/` |

## Estefania Laredo — pruebas y experiencia de usuario

| Pregunta | Respuesta corta | Archivo |
|---|---|---|
| ¿Qué validaciones tiene la solicitud? | Teléfono de 8 dígitos que empieza con 6 o 7, tipo de vivienda obligatorio, motivación de al menos 20 caracteres | `lib/views/request_view.dart`, `lib/widgets/form_fields.dart` |
| ¿Cómo ve el usuario que algo carga o falla? | Barra de progreso y mensaje con "Reintentar" | `lib/widgets/screen_state.dart` |
| ¿Cómo se guardan los favoritos? | Tabla `favoritos` en SQLite con clave `(user_id, mascota_id)` | `lib/data/local/` |
| ¿Cuáles son los 3 casos de prueba? | Contraseña incorrecta, solicitud y duplicado, favorito tras reiniciar | `docs/informe.md` §4, `docs/evidencias/` |
| ¿Qué cambiaron de la interfaz? | Las 3 observaciones de la revisión de UX ya se aplicaron: recuperar contraseña, ir a "Mis solicitudes" tras un duplicado y listas vacías que explican qué hacer | `docs/qa/revision_ux.md`, `lib/views/login_view.dart`, `lib/views/request_view.dart`, `lib/widgets/empty_state.dart` |
| ¿Por qué el mapa no muestra coordenadas? | Regla heredada de Red Huella: se muestra dirección y marcador, no números | `lib/widgets/mapa_refugio.dart` |

## Uso de IA

Responder con transparencia: qué hizo cada asistente, qué revisó el equipo y
qué cambió en la integración. Todo está en `docs/registro_ia.md`.
