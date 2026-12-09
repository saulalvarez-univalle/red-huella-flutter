# Informe — Red Huella Flutter

Proyecto Integrador Final Flutter · Universidad Privada del Valle

Integrantes: Saul Alvarez · Estefania Laredo · Fecha: 09/12/2026

Repositorio: https://github.com/saulalvarez-univalle/red-huella-flutter

Tablero: https://trello.com/b/F9d17KYN/red-huella-flutter-sprint-final

## 1. Objetivo

Construir una app Flutter para Android en la que un adoptante inicia sesión,
consulta mascotas de refugios verificados, ve dónde está el refugio en un mapa,
registra una solicitud de adopción en la nube y guarda favoritos en el
dispositivo. Un refugio publica mascotas con foto. La app retoma el sistema web
Red Huella como referencia de producto, con infraestructura y datos nuevos.

## 2. Funciones implementadas

| Función | Pantalla / ruta | Tecnología |
|---|---|---|
| Inicio de sesión, registro y cierre de sesión | `/login`, `/registro` | Firebase Auth + perfil en Firestore |
| Rutas protegidas (sin sesión → `/login`; `/publicar` solo refugio) | `redirect` de go_router | Firebase Auth |
| Catálogo de mascotas de refugios verificados | `/mascotas` | Firestore (lectura) |
| Detalle de mascota y refugio | `/mascotas/:id` | Firestore + SQLite |
| Mapa del refugio con marcador y atribución | `/refugios/:id/mapa` | flutter_map + OpenStreetMap |
| Solicitud de adopción validada | `/mascotas/:id/solicitud` | Firestore (escritura) |
| Mis solicitudes | `/mis-solicitudes` | Firestore (lectura) |
| Favoritos sin conexión | `/favoritos` | SQLite (lectura, escritura, borrado) |
| Publicar mascota con foto | `/publicar` | Cloudinary + Firestore |

**Arquitectura MVVM.** Cada pantalla (View) observa un ViewModel
(`ChangeNotifier`) que expone carga, error y datos. El ViewModel usa contratos
de repositorio (`lib/data/repositories/`). Las implementaciones concretas
(Firebase, SQLite, Cloudinary) se inyectan con `provider` desde `main.dart`.
Las vistas no importan Firebase ni sqflite, y los ViewModels se prueban con
repositorios falsos.

**Asincronía y errores.** Todas las operaciones usan `async/await`. Un
`ScreenModel` común muestra una barra de progreso mientras se trabaja y
traduce los errores a mensajes en español: credenciales incorrectas, sin
conexión, permiso denegado, solicitud duplicada o Cloudinary sin configurar.

**Mejoras por la revisión de UX (RH-11).** Las tres observaciones de
Estefania se aplicaron: enlace "¿Olvidaste tu contraseña?" (correo de
restablecimiento de Firebase), botón "Ver mis solicitudes" cuando una
solicitud se rechaza por duplicada y listas vacías con ícono e indicación de
qué hacer.

## 3. Bases de datos

**Cloud Firestore (nube).** Colecciones `users`, `albergues`, `mascotas` y
`solicitudes_adopcion`. Las reglas (`firestore.rules`) exigen sesión para
leer; una solicitud solo la crea su adoptante, con estado `Pendiente` y el
refugio de la mascota; cada adoptante lee solo sus solicitudes; solo el dueño
de un refugio verificado publica mascotas en él. Se prueban con 24 casos
contra el emulador y están desplegadas en el proyecto real `red-huella-flutter`
(Firestore en `nam5`, Auth con correo y contraseña).

**SQLite (local).** Tabla `favoritos` con clave `(user_id, mascota_id)`, en
`red_huella.db`. Guarda nombre, especie, foto y refugio para mostrarlos sin
conexión. Cada usuario ve solo sus favoritos.

**Cloudinary (archivos).** Subida *unsigned* con el preset exclusivo
`redhuella_flutter` (carpeta `redhuella-flutter-demo`); `cloud_name` y
`upload_preset` se pasan por `--dart-define` y el API Secret nunca está en el
repositorio ni en la app. La URL devuelta se guarda en `mascotas.fotosUrls`.
Probado el 06/12: el refugio publicó a Toby con foto y apareció en el catálogo.

## 4. Pruebas

Automatizadas (08/12/2026): `flutter analyze` sin problemas; `flutter test`
26/26 (ViewModels, rutas protegidas, SQLite, errores de Firebase, mapa y
Cloudinary con cliente simulado); reglas de Firestore 24/24.

Pruebas funcionales en el emulador Android contra Firebase local (capturas y
video del recorrido en `docs/evidencias/`):

| # | Caso | Pasos | Resultado esperado | Resultado obtenido |
|---|---|---|---|---|
| 1 | Inicio de sesión con contraseña incorrecta | Correo válido + contraseña errónea → Ingresar | Mensaje claro, sin entrar | "Correo o contraseña incorrectos." (captura 03) |
| 2 | Solicitud de adopción y duplicado | Detalle de Luna → Solicitar → formulario válido → Enviar; repetir | Documento `Pendiente` en Firestore; el segundo intento se rechaza | Documento creado en `solicitudes_adopcion`; "Ya tienes una solicitud activa para esta mascota." (capturas 10 y 11) |
| 3 | Favorito persiste tras reiniciar | Guardar Luna en favoritos → cerrar la app → abrir Favoritos | Luna sigue en la lista | Luna aparece; la base `red_huella.db` existe en el dispositivo (captura 12) |

El 07/12 se repitió el recorrido contra el proyecto Firebase real: inicio de
sesión, catálogo leído de la nube y solicitud de Luna guardada como
`Pendiente` en `solicitudes_adopcion` (capturas 19 y 20).

Durante la prueba se encontraron y corrigieron dos fallas: Android bloqueaba
HTTP sin cifrar hacia el emulador de Firebase (se permitió solo en debug) y
faltaba el permiso `INTERNET` en el manifiesto principal.

Estefania Laredo repitió los 3 casos el 08/12 desde el APK contra el proyecto
real; los tres pasaron (`docs/qa/resultados_estefania.md`). Sus capturas,
tomadas en su celular, están en `docs/evidencias/estefania/`.

## 5. Aportes del equipo

| Integrante | Aporte |
|---|---|
| Saul Alvarez | Coordinación, tablero, alcance, integración de ramas y PR, pruebas en emulador, documentación |
| Estefania Laredo | Creó el proyecto Firebase `red-huella-flutter`; revisión de UX desde su cuenta (`docs/qa/revision_ux.md`, PR #7); ejecución de las 3 pruebas en celular (`docs/qa/resultados_estefania.md`) |

Uso de IA (permitido por la consigna): Claude Code, Codex y Gemini trabajaron
desde la cuenta de Saul, en ramas separadas y con la línea `Co-Authored-By`
en sus commits. El detalle está en `docs/registro_ia.md`.

## 6. Limitaciones y próximos pasos

- El proyecto Firebase lo creó Estefania con su cuenta porque la de Saul
  alcanzó la cuota de proyectos; Saul es propietario y despliega reglas.
- Cloudinary usa el plan gratuito, que permite un solo entorno: el preset y la
  carpeta son exclusivos del proyecto, pero la cuenta es compartida.
- Fuera de alcance: administración, seguimiento posadopción y notificaciones.
