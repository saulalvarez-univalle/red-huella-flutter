# Registro de uso de IA y de aportes

La consigna permite usar IA. Este registro deja constancia de qué hizo cada
asistente, desde qué cuenta y con qué resultado, para que la autoría en GitHub
no se confunda con aportes humanos.

Todos los asistentes se ejecutan en el equipo de Saul Alvarez, con su cuenta de
GitHub (`saulalvarez-univalle`). Sus commits llevan la línea
`Co-Authored-By` del asistente correspondiente.

| Fecha (America/La_Paz) | Agente | Tarea | Rama / commit | Resultado |
|---|---|---|---|---|
| 02/12/2026 | Claude Code (Opus) | Revisión de la consigna y del sistema web Red Huella; alcance, MVP, backlog, contratos MVVM, tablero Trello | `main` (01894ac, 8f4ff10) | `docs/01_alcance_mvp.md`, tablero con 17 tarjetas |
| 02/12/2026 | Codex (codex-cli 0.167) | Vistas, ViewModels, go_router, SQLite y repositorios de demostración | `feature/mvvm-rutas-sqlite` · [PR #1](https://github.com/saulalvarez-univalle/red-huella-flutter/pull/1) | 9 pantallas, 7/7 pruebas. Su sandbox no podía escribir en Git: los commits los registró el integrador con `Co-Authored-By: Codex` |
| 02/12/2026 | Gemini en Antigravity (agy) | Firebase Auth/Firestore, mapa OSM, Cloudinary, reglas, semilla y plan de pruebas | `feature/firebase-mapa-cloudinary` · [PR #2](https://github.com/saulalvarez-univalle/red-huella-flutter/pull/2) | 17/17 pruebas Flutter y 24/24 de reglas en emulador. Commits propios con `Co-Authored-By: Gemini` |
| 02/12/2026 | Claude Code (Opus) | Revisión del PR #2: se quitaron los valores de Cloudinary del sistema original | `feature/firebase-mapa-cloudinary` | La cuenta Cloudinary será propia del proyecto |
| 04/12/2026 | Claude Code (Opus) | Integración de ambas ramas, `main.dart` con repositorios reales, mapa en su ruta, prueba en emulador Android | `integracion` (16caf30, 16e8c5a) | 25/25 pruebas Flutter, 24/24 de reglas, 15 capturas en `docs/evidencias/`; corrigió HTTP sin cifrar en debug y el permiso `INTERNET` |
| 04/12/2026 | Claude Code (Opus) | README, informe, guion de demo, guía de defensa y paquetes de las Tareas 2 y 3 | `integracion` | Borradores; los aportes de Estefania quedan marcados como pendientes |

| 06/12/2026 | Claude Code (Opus) | Preset *unsigned* `redhuella_flutter` en Cloudinary (autorizado por Saul) y prueba de publicar con foto en el emulador | `cloudinary-propio` | Foto en `res.cloudinary.com`, capturas 16–18 |
| 08–09/12/2026 | Claude Code (Opus) | Mejoras de UX pedidas por Estefania, datos de demostración, informe en Word y orden de sus capturas | PR #9, #10, #12, #13 y commits 6f524ff y dfe4568 del PR #11 | Los commits 6f524ff, dfe4568, 0602644 y 437e61f no llevan `Co-Authored-By`; se registran aquí |
| 10–11/12/2026 | Claude Code (Opus) | Video demostrativo (grabación, montaje y narración sintética), presentación, relación de aportes y listas de verificación en Trello | `entrega-evidencias-finales` | Material para la entrega final; lo revisan ambos integrantes |

## Bloqueos de infraestructura

- **Proyecto Firebase propio:** `firebase projects:create` falla porque se agotó la
  cuota de proyectos de Google Cloud de la cuenta. Se cerró un proyecto antiguo
  (autorizado por Saul), pero los proyectos cerrados siguen contando unos 30 días.
  Mientras tanto se desarrolló con emuladores (`demo-redhuella-flutter`).
  **Resuelto el 07/12:** Estefania creó `red-huella-flutter` con su cuenta y
  agregó a Saul como propietario. Claude Code, desde la sesión de Saul,
  activó Auth con correo/contraseña en la consola, desplegó reglas e índices,
  registró la app Android, sembró datos sintéticos (`tool/sembrar_nube.mjs`,
  sin cuentas de servicio) y probó inicio de sesión, catálogo y solicitud
  contra la nube (capturas 19 y 20).
- **Cloudinary:** el plan gratuito de Saul permite un solo entorno (`advd7nre`). Se creó un preset y una carpeta exclusivos para este proyecto.
- **Estefania:** colaboradora del repositorio (`EstefaniaLaredo`) desde el 06/12; creó el proyecto Firebase `red-huella-flutter` el 07/12.

## Aportes humanos

- **Estefania Laredo:** colaboradora (`EstefaniaLaredo`); revisión de UX con commits propios y PR #7, fusionado el 07/12. Creó el proyecto Firebase (07/12). Ejecutó los 3 casos de prueba desde el APK en su celular (PR #11). Pendiente: revisar el video.
- **Saul Alvarez:** confirmar la distribución, revisar y aprobar los PR, grabar
  el video con Estefania.
