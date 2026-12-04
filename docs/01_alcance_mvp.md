# Red Huella Flutter — Alcance del sprint y MVP

Proyecto Integrador Final Flutter · Universidad Privada del Valle
Integrantes: **Saul Alvarez** y **Estefania Laredo** · Zona horaria: America/La_Paz
Sprint: 02/12/2026 → 09/12/2026 (tres hitos: 02/12, 07/12 y 09/12, 12:00)

Referencia de producto: el sistema web Red Huella
(`github.com/saulalvarez-univalle/Sistemas-de-Adopciones`, React + Firebase).
Esta app **no** reutiliza su proyecto de Firebase ni sus datos: usa un entorno
de demostración separado (emuladores locales, proyecto `demo-redhuella-flutter`)
con datos sintéticos.

---

## 1. Tema y objetivo del sprint

**Tema:** adopción responsable de mascotas en Bolivia.

**Objetivo del sprint:** entregar una app Flutter (Android) en la que un
adoptante inicia sesión, consulta mascotas de refugios verificados, ve en un
mapa OSM dónde está el refugio, registra una solicitud de adopción que se
guarda en Firestore y marca favoritos que quedan en SQLite del dispositivo. Un
refugio de demostración publica una mascota con una foto subida a Cloudinary.

## 2. Recorrido MVP (el que se demuestra)

1. **Iniciar sesión** (Firebase Auth, correo y contraseña). Sin sesión, las
   rutas protegidas redirigen al inicio de sesión.
2. **Consultar mascotas** disponibles (Firestore `mascotas`, solo de refugios
   verificados y activos, como en Red Huella).
3. **Ver detalle** de la mascota y su refugio, con foto (Cloudinary).
4. **Ver ubicación del refugio** en un mapa flutter_map/OSM con marcador y
   atribución visible (sin mostrar coordenadas en texto, regla heredada).
5. **Registrar solicitud de adopción** con formulario validado → documento en
   Firestore `solicitudes_adopcion` con estado `Pendiente`.
6. **Guardar como favorita** → fila en SQLite (`favoritos`), consultable sin
   conexión en la pantalla Favoritos.
7. **Cerrar sesión.**

Recorrido complementario (rol refugio de demostración): **publicar mascota**
con foto elegida de la galería → subida *unsigned* a Cloudinary → URL guardada
en `mascotas.fotosUrls` → visible en el catálogo.

## 3. Roles

| Rol (valor de `users.rol`) | En esta app | Notas |
|---|---|---|
| `Adoptante` | Recorrido principal | Se registra desde la app |
| `Albergue/Refugio` | Publicar mascota con foto | Cuenta de demostración sembrada; su refugio queda `Verificado` |
| `Admin`, `Superusuario`, `Servicio` | Fuera de alcance | Existen en la web; no se implementan en el sprint |

## 4. Pantallas (go_router)

| Ruta | Pantalla | Protegida | Datos |
|---|---|---|---|
| `/login` | Inicio de sesión | No | Auth |
| `/registro` | Registro de adoptante | No | Auth + `users` |
| `/mascotas` | Catálogo (inicio) | Sí | Firestore lectura |
| `/mascotas/:id` | Detalle de mascota y refugio | Sí | Firestore + SQLite |
| `/mascotas/:id/solicitud` | Formulario de solicitud | Sí | Firestore escritura |
| `/refugios/:id/mapa` | Mapa del refugio | Sí | flutter_map + OSM |
| `/favoritos` | Favoritos guardados | Sí | SQLite lectura/borrado |
| `/mis-solicitudes` | Solicitudes enviadas | Sí | Firestore lectura |
| `/publicar` | Publicar mascota con foto | Sí, rol refugio | Cloudinary + Firestore |

## 5. Arquitectura

MVVM: **View** (widgets, `lib/views/`) → **ViewModel** (`ChangeNotifier`,
`lib/viewmodels/`) → **Repository** (contratos en `lib/data/repositories/`) →
fuentes de datos (`lib/data/remote/` Firebase y Cloudinary;
`lib/data/local/` SQLite). Inyección con `provider`. Las vistas no importan
Firebase ni sqflite.

## 6. Datos

### Nube — Cloud Firestore (subconjunto del modelo de Red Huella)

| Colección | Campos usados | Propósito |
|---|---|---|
| `users/{uid}` | `uid`, `nombreCompleto`, `email`, `rol`, `estadoCuenta`, `fechaRegistro` | Perfil y rol |
| `albergues/{id}` | `userId`, `nombreRefugio`, `descripcion`, `direccion`, `telefonoContacto`, `departamentoId`, `latitud`, `longitud`, `estadoVerificacion`, `activo` | Refugio y ubicación del mapa |
| `mascotas/{id}` | `albergueId`, `nombre`, `especie`, `raza`, `edadAproximada`, `sexo`, `tamano`, `descripcion`, `fotosUrls`, `estadoAdopcion`, `activo`, `fechaRegistro` | Catálogo |
| `solicitudes_adopcion/{id}` | `adoptanteUserId`, `mascotaId`, `albergueId`, `datosSolicitante{nombre, telefono, tipoVivienda, motivacion}`, `estado`, `fechaSolicitud` | Solicitud del adoptante |

Reglas: lectura de mascotas y refugios solo con sesión; una solicitud solo la
crea su adoptante, con `estado == "Pendiente"` y el `albergueId` de la mascota;
cada adoptante lee solo sus solicitudes; solo el dueño de un refugio
verificado publica mascotas en él.

### Local — SQLite (sqflite)

| Tabla | Columnas | Propósito |
|---|---|---|
| `favoritos` | `mascota_id` (PK compuesta con `user_id`), `user_id`, `nombre`, `especie`, `foto_url`, `refugio_nombre`, `fecha_agregado` | Favoritos por usuario en el dispositivo, visibles sin conexión |

### Archivos — Cloudinary

Subida *unsigned* con `cloud_name` y `upload_preset` públicos, carpeta
`redhuella-flutter-demo`. El API Secret nunca va en el repositorio ni en la app.

## 7. Backlog priorizado y criterios de aceptación

| ID | Historia / tarea | Prioridad | Responsable propuesto | Criterio de aceptación |
|---|---|---|---|---|
| RH-01 | Alcance, tablero y repositorio | Alta | Saul (coordinación) | Tablero con 5 listas y tarjetas; repo con README y primer commit |
| RH-02 | Estructura MVVM + go_router (≥4 pantallas) | Alta | Codex → integra Saul | Navegación entre 4+ pantallas; vistas sin imports de Firebase/sqflite |
| RH-03 | Firebase Auth: registro, inicio y cierre de sesión | Alta | Gemini → integra Saul | Sin sesión, `/mascotas` redirige a `/login`; cierre de sesión vuelve a `/login` |
| RH-04 | Catálogo y detalle desde Firestore | Alta | Gemini (datos) + Codex (vista) | Se listan solo mascotas activas de refugios verificados |
| RH-05 | Solicitud de adopción en Firestore | Alta | Gemini (datos) + Codex (vista) | Formulario validado crea documento `Pendiente`; duplicado o error muestra mensaje claro |
| RH-06 | Favoritos en SQLite | Alta | Codex | Marcar/desmarcar persiste tras reiniciar la app; lista en `/favoritos` |
| RH-07 | Mapa OSM del refugio | Alta | Gemini | Marcador en la ubicación del refugio y atribución "© OpenStreetMap contributors" visible |
| RH-08 | Foto en Cloudinary (publicar mascota) | Alta | Gemini | La foto subida aparece en el catálogo con URL `res.cloudinary.com`; sin secretos en el repo |
| RH-09 | Async, carga, validaciones y errores | Media | Codex + Gemini | Indicadores de carga; mensajes en español ante sin red, credenciales erróneas y campos vacíos |
| RH-10 | Reglas de Firestore + datos sintéticos | Media | Gemini → revisa Saul | Reglas desplegadas en el proyecto demo; datos `@redhuella.test` |
| RH-11 | Revisión de UX (identidad Red Huella) | Media | Estefania (pendiente de aporte humano) | Observaciones registradas en PR o tarjeta |
| RH-12 | Pruebas: recorrido completo y 3 casos | Media | Estefania + Gemini QA | 3 casos con resultado real y evidencia |
| RH-13 | README, informe (≤3 págs.), guion de demo y defensa | Media | Saul + Estefania | Documentos en `docs/` y `entrega/` |
| RH-14 | Video de demostración con ambos integrantes | Media | Saul + Estefania (humano) | Enlace al video en README e informe |

## 8. Distribución propuesta (pendiente de confirmación humana)

| Integrante / agente | Responsabilidad |
|---|---|
| **Saul Alvarez** | Coordinación, integración de ramas y PR, Firebase demo, defensa de arquitectura e integración |
| **Estefania Laredo** | Revisión de UX y pruebas funcionales, casos de prueba, defensa de pruebas y experiencia de usuario |
| Claude Code (asistente) | Tablero, alcance, contratos MVVM, integración y documentación, bajo la cuenta de Saul |
| Codex (asistente) | Vistas, ViewModels, go_router y SQLite (rama `feature/mvvm-rutas-sqlite`) |
| Gemini en Antigravity (asistente) | Firebase Auth/Firestore, OSM, Cloudinary y QA (rama `feature/firebase-mapa-cloudinary`) |

Los aportes de los asistentes se registran en `docs/registro_ia.md`. Ningún
commit se hace a nombre de Estefania: sus aportes deben salir de su propia
cuenta de GitHub.
