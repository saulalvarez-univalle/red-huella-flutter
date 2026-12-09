# Tarea 3 · Entrega final (09/12/2026, 12:00)

Paquete para publicar en Teams. La publicación la hace un integrante.

## Lista de requisitos de la consigna

| Requisito | Dónde | Estado |
|---|---|---|
| MVVM + go_router (4+ pantallas) | `lib/viewmodels`, `lib/views`, `lib/app/router.dart` (9 rutas) | Hecho |
| SQLite con lectura y escritura | `lib/data/local/` · favoritos | Hecho, probado en emulador |
| Firestore con lectura y escritura | catálogo, solicitudes, publicar | Hecho, probado en el proyecto real `red-huella-flutter` (capturas 19–20) |
| Firebase Auth + función protegida | `redirect`; `/publicar` solo refugio | Hecho |
| flutter_map/OSM con marcador y atribución | `lib/widgets/mapa_refugio.dart` | Hecho |
| Cloudinary sin secretos | `lib/data/remote/imagen_repository_cloudinary.dart`, preset `redhuella_flutter` | Hecho, probado en emulador (capturas 16–18) |
| Mejoras de la revisión de UX | recuperar contraseña, botón a "Mis solicitudes", listas vacías | Hecho, probado en la nube (capturas 21–23) |
| async/await, carga, validaciones y errores | `ScreenModel`, `ScreenState`, `form_fields.dart` | Hecho |
| Git, GitHub y Trello | repositorio, PR, tablero | Hecho |
| README | `README.md` | Hecho |
| Informe (máx. 3 páginas) | `docs/informe.md` · `Informe_RedHuellaFlutter.docx` (2 páginas en Word, 09/12) | Hecho |
| 3 pruebas con resultados | `docs/informe.md` §4, `docs/evidencias/` | Hechas por el integrador y por Estefania (08/12); faltan sus capturas |
| Video con ambos integrantes | `docs/guion_demo.md` | Pendiente (humano) |

## Archivos para subir

- `Informe_RedHuellaFlutter.docx` (generado desde `docs/informe.md`; copia en Descargas).
- Video del recorrido técnico: `docs/evidencias/demo_recorrido.mp4`.
- APK para probar en un celular: se genera con `flutter build apk --release` y los `--dart-define` del README (no se versiona).
- Video con ambos integrantes: _pendiente_.

## Enlaces para Teams

- Repositorio: https://github.com/saulalvarez-univalle/red-huella-flutter
- Tablero: https://trello.com/b/F9d17KYN/red-huella-flutter-sprint-final
- Informe: https://github.com/saulalvarez-univalle/red-huella-flutter/blob/main/docs/informe.md
- Video: _pendiente_

## Pendiente antes de publicar

- [ ] Video grabado por ambos (guion en `docs/guion_demo.md`).
- [x] Proyecto Firebase real (creado por Estefania, 07/12) conectado y probado.
- [x] Revisión de UX de Estefania aplicada en la app.
- [x] Estefania: ejecutó los 3 casos desde el APK y registró resultados y su aporte (PR #11). Faltan sus capturas.
- [x] Tarea 3 entregada en Teams el 09/12 a las 11:15 (informe, APK, video del recorrido, repositorio y Trello).
- [ ] Fusionar los PR pendientes en `main`.
- [x] Cloudinary: preset propio y publicación con foto probada (06/12).
- [ ] Ensayar la defensa con `docs/guia_defensa.md`.
