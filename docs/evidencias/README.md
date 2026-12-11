# Evidencias del recorrido en el emulador Android

Capturas tomadas el 04/12/2026 (America/La_Paz) por el integrador con Claude
Code, en el emulador Android `Pixel_Practica_Flutter` (API 36). La app usa los
emuladores locales de Firebase (`demo-redhuella-flutter`, Auth 9099 y Firestore
8085) sembrados con `tool/sembrar_demo.mjs`. Todos los datos son sintéticos
(`@redhuella.test`).

Comando: `flutter run --dart-define=USAR_EMULADORES=true`

| # | Captura | Qué demuestra | Resultado |
|---|---|---|---|
| 1 | `01_login.png` | Pantalla de inicio de sesión (ruta `/login`) | OK |
| 2 | `02_validacion_login.png` | Validación de campos vacíos | Mensajes "Escribe un correo válido." y "Usa al menos 6 caracteres." |
| 3 | `03_error_credenciales.png` | Contraseña incorrecta contra Firebase Auth | "Correo o contraseña incorrectos." |
| 4 | `04_catalogo.png` | Catálogo leído de Firestore (6 mascotas de refugios verificados) | OK |
| 5 | `05_detalle.png` | Detalle de mascota y refugio | OK |
| 6 | `06_favorito_guardado.png` | Guardar en favoritos (SQLite) | Botón cambia a "Quitar de favoritos" |
| 7 | `07_mapa_osm.png` | Mapa OSM con marcador y atribución, sin coordenadas en texto | OK |
| 8 | `08_validacion_solicitud.png` | Validación del formulario de solicitud | Teléfono, vivienda y motivación obligatorios |
| 9 | `09_solicitud_completa.png` | Formulario lleno | OK |
| 10 | `10_solicitud_enviada.png` | Solicitud creada en Firestore `solicitudes_adopcion` con estado `Pendiente` | Documento verificado en el emulador |
| 11 | `11_solicitud_duplicada.png` | Segunda solicitud para la misma mascota | "Ya tienes una solicitud activa para esta mascota." |
| 12 | `12_favoritos_sqlite.png` | Favorito visible después de cerrar y abrir la app | Persiste en `red_huella.db` |
| 13 | `13_sesion_cerrada.png` | Cerrar sesión vuelve a `/login` | OK |
| 14 | `14_publicar.png` | Rol refugio: formulario de publicar mascota con foto | OK |
| 15 | `15_cloudinary_sin_configurar.png` | Publicar sin Cloudinary configurado | Error claro: "La subida de imágenes a Cloudinary no está configurada." |
| 16 | `16_publicar_con_foto.png` | Rol refugio: formulario completo con foto elegida de la galería (06/12) | OK |
| 17 | `17_publicacion_cloudinary.png` | Toby aparece primero en el catálogo con su foto | Foto subida a `res.cloudinary.com/advd7nre/.../redhuella-flutter-demo/`; URL guardada en `mascotas.fotosUrls` |
| 18 | `18_detalle_foto_cloudinary.png` | Detalle de Toby con la foto de Cloudinary | OK |
| 19 | `19_nube_catalogo.png` | **Proyecto Firebase real** (07/12): inicio de sesión con Firebase Auth y catálogo leído de Firestore en la nube | 6 mascotas de 3 refugios verificados |
| 20 | `20_nube_solicitud.png` | **Proyecto Firebase real**: solicitud de Luna enviada | Documento `Pendiente` verificado en `solicitudes_adopcion` de `red-huella-flutter` |
| 21 | `21_duplicado_ver_solicitudes.png` | Mejora de UX (08/12, nube): solicitud repetida de Luna | Mensaje claro y botón "Ver mis solicitudes", que abre la lista con Luna `Pendiente` |
| 22 | `22_favoritos_vacio.png` | Mejora de UX: Favoritos sin datos | Ícono, mensaje e indicación de qué hacer |
| 23 | `23_recuperar_contrasena.png` | Mejora de UX (nube): "¿Olvidaste tu contraseña?" | Firebase acepta el pedido; aviso que no revela si el correo existe |

## Video del recorrido

`demo_recorrido.mp4` (1 min 44 s, grabado el 04/12/2026 con la grabación de
pantalla de Android, sin voz): inicio de sesión → catálogo → detalle de Canela
→ guardar en favoritos → mapa OSM → solicitud con validaciones → Mis
solicitudes → Favoritos → cerrar sesión. Es una evidencia técnica; el video
con ambos integrantes se graba aparte (`docs/guion_demo.md`).

`video_demostrativo.mp4` (5 min 52 s, 10/12/2026): recorrido completo en el
emulador Android contra los emuladores de Firebase, con subtítulos y narración
de **voz sintética** (no es la voz de los integrantes). Incluye validaciones,
error de credenciales, catálogo, mapa, favoritos sin conexión, solicitud,
duplicado, publicación con foto en Cloudinary y cierre de sesión, más las
capturas del proyecto real y de las pruebas de Estefania.

## Hallazgos corregidos durante la prueba

- Android bloqueaba HTTP sin cifrar hacia `10.0.2.2`, por lo que Auth fallaba
  con un error genérico. Se agregó `network_security_config.xml` **solo en
  debug** y solo para los hosts de los emuladores.
- El manifiesto principal no declaraba el permiso `INTERNET`; sin él, la
  versión release no podría conectarse a Firebase, OSM ni Cloudinary.

Las capturas 01–18 usan los emuladores locales; 19–23, el proyecto Firebase real.

Estas pruebas no reemplazan las pruebas funcionales que hará Estefania (RH-12).

## Capturas de Estefania Laredo (`estefania/`)

Tomadas por Estefania en su celular Android con el APK, contra el proyecto
real, y enviadas a Saul por Teams el 09/12: contraseña incorrecta, solicitud
duplicada y favorito guardado. Su correo y su teléfono están tapados.
