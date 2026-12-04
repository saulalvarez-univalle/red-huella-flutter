# Guion de demostración (video, 5–7 minutos)

Lo graban **ambos integrantes**; cada uno presenta su parte con su voz. Antes
de grabar: emuladores de Firebase encendidos, `node tool/sembrar_demo.mjs`
ejecutado, app abierta con `flutter run --dart-define=USAR_EMULADORES=true` y
sin sesión iniciada.

| Tiempo | Quién | Qué se muestra | Qué se dice |
|---|---|---|---|
| 0:00–0:30 | Saul | Pantalla de inicio de sesión | Presentación del equipo, tema (adopción responsable en Bolivia) y objetivo del sprint |
| 0:30–1:15 | Saul | Repositorio (estructura `lib/`), tablero Trello | MVVM: View → ViewModel → Repository → Firebase/SQLite/Cloudinary; PR por componente; tablero con 5 listas |
| 1:15–1:45 | Estefania | Ingresar vacío y con contraseña incorrecta | Validaciones y mensajes claros (prueba 1) |
| 1:45–2:15 | Estefania | Inicio de sesión con la cuenta adoptante → catálogo | Firebase Auth; el catálogo se lee de Firestore y muestra solo refugios verificados |
| 2:15–2:45 | Estefania | Detalle de Luna → Ver ubicación | Mapa OSM con marcador y atribución visible; no se muestran coordenadas |
| 2:45–3:30 | Estefania | Solicitar adopción: enviar vacío, luego completo; repetir | Validaciones, documento `Pendiente` en Firestore, duplicado rechazado (prueba 2) |
| 3:30–4:00 | Saul | Guardar en favoritos → cerrar la app → abrir Favoritos | SQLite: el favorito persiste (prueba 3) |
| 4:00–4:45 | Saul | Cerrar sesión → ingresar como refugio → Publicar mascota con foto | Rol refugio y ruta protegida; subida a Cloudinary (o el mensaje de configuración si aún no hay cuenta) |
| 4:45–5:30 | Ambos | `flutter test` y reglas de Firestore en la terminal | 25/25 y 24/24; qué aprendimos y qué sigue |

Consejos: grabar en 1080p, aumentar el tamaño de letra de la terminal, no
mostrar archivos `.env` ni la consola de Cloudinary con el API Secret.
