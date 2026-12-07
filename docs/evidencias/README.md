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

## Video del recorrido

`demo_recorrido.mp4` (1 min 44 s, grabado el 04/12/2026 con la grabación de
pantalla de Android, sin voz): inicio de sesión → catálogo → detalle de Canela
→ guardar en favoritos → mapa OSM → solicitud con validaciones → Mis
solicitudes → Favoritos → cerrar sesión. Es una evidencia técnica; el video
con ambos integrantes se graba aparte (`docs/guion_demo.md`).

## Hallazgos corregidos durante la prueba

- Android bloqueaba HTTP sin cifrar hacia `10.0.2.2`, por lo que Auth fallaba
  con un error genérico. Se agregó `network_security_config.xml` **solo en
  debug** y solo para los hosts de los emuladores.
- El manifiesto principal no declaraba el permiso `INTERNET`; sin él, la
  versión release no podría conectarse a Firebase, OSM ni Cloudinary.

Estas pruebas no reemplazan las pruebas funcionales que hará Estefania (RH-12).
