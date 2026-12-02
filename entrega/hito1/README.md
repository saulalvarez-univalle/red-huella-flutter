# Tarea 1 · Planificación — Red Huella Flutter

Fecha: 02/12/2026 · Integrantes: Saul Alvarez y Estefania Laredo

## Enlaces

| Recurso | Enlace |
|---|---|
| Repositorio GitHub | https://github.com/saulalvarez-univalle/red-huella-flutter |
| Tablero Trello | https://trello.com/b/F9d17KYN/red-huella-flutter-sprint-final |
| Alcance, MVP y backlog | https://github.com/saulalvarez-univalle/red-huella-flutter/blob/main/docs/01_alcance_mvp.md |
| Primer commit (arranque Flutter) | https://github.com/saulalvarez-univalle/red-huella-flutter/commit/01894acdf68d86ed54143a363342fd2cc68aa513 |
| Primer avance integrado (PR #1: MVVM, rutas, SQLite) | https://github.com/saulalvarez-univalle/red-huella-flutter/pull/1 |

## Resumen

- **Tema:** adopción responsable de mascotas en Bolivia.
- **MVP:** iniciar sesión → consultar mascotas y refugio → ver ubicación en
  mapa OSM → registrar solicitud de adopción en Firestore → guardar
  favoritos en SQLite → cerrar sesión. Un refugio publica una mascota con
  foto en Cloudinary.
- **Pantallas (go_router):** login, registro, catálogo, detalle, solicitud,
  mapa del refugio, favoritos, mis solicitudes y publicar.
- **Datos:** Firestore (`users`, `albergues`, `mascotas`,
  `solicitudes_adopcion`) y SQLite (`favoritos`).
- **Distribución:** Saul, coordinación, arquitectura e integración
  (Firebase, mapa y Cloudinary). Estefania, revisión de UX, pruebas,
  informe y video.

## Estado al cierre del hito

- Tablero con 5 listas y tareas con responsable, criterio y fecha.
- Repositorio con app Flutter inicial, README, alcance y PR #1 abierto
  (`flutter analyze` sin problemas, 7 de 7 pruebas).
- Pendiente: primer commit de Estefania desde su propia cuenta y
  configuración del proyecto Firebase y de Cloudinary.
