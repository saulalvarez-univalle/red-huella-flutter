# Guion de demostración (video, 5–7 minutos)

Lo graban **ambos integrantes**; cada uno presenta su parte con su voz. Antes
de grabar: app conectada al proyecto Firebase real `red-huella-flutter` (APK
release o `flutter run` con los `--dart-define` del README), datos de
`node tool/sembrar_nube.mjs` cargados y sin sesión iniciada. La pantalla del
celular se comparte en la llamada de Teams o se graba con el grabador de
pantalla de Android.

| Tiempo | Quién | Qué se muestra | Qué se dice |
|---|---|---|---|
| 0:00–0:30 | Saul | Pantalla de inicio de sesión | Presentación del equipo, tema (adopción responsable en Bolivia) y objetivo del sprint |
| 0:30–1:15 | Saul | Repositorio (estructura `lib/`), tablero Trello | MVVM: View → ViewModel → Repository → Firebase/SQLite/Cloudinary; PR por componente; tablero con 5 listas |
| 1:15–1:45 | Estefania | Ingresar vacío y con contraseña incorrecta; tocar "¿Olvidaste tu contraseña?" | Validaciones y mensajes claros (prueba 1); la recuperación fue una mejora de su revisión de UX |
| 1:45–2:15 | Estefania | Inicio de sesión con la cuenta adoptante → catálogo | Firebase Auth; el catálogo se lee de Firestore y muestra solo refugios verificados |
| 2:15–2:45 | Estefania | Detalle de Luna → Ver ubicación | Mapa OSM con marcador y atribución visible; no se muestran coordenadas |
| 2:45–3:30 | Estefania | Solicitar adopción: enviar vacío, luego completo; repetir y tocar "Ver mis solicitudes" | Validaciones, documento `Pendiente` en Firestore, duplicado rechazado con salida a "Mis solicitudes" (prueba 2 y mejora de UX) |
| 3:30–4:00 | Saul | Favoritos vacío → guardar en favoritos → cerrar la app → abrir Favoritos | Lista vacía con indicación (mejora de UX); SQLite: el favorito persiste (prueba 3) |
| 4:00–4:45 | Saul | Cerrar sesión → ingresar como refugio → Publicar mascota con foto | Rol refugio y ruta protegida; la foto se sube a Cloudinary y la mascota aparece en el catálogo |
| 4:45–5:30 | Ambos | `flutter test` y reglas de Firestore en la terminal; consola de Firebase (Authentication y Firestore) | 26/26 y 24/24; el proyecto Firebase lo creó Estefania; qué aprendimos y qué sigue |

Consejos: grabar en 1080p, aumentar el tamaño de letra de la terminal, no
mostrar el archivo `.env`, la contraseña de las cuentas de demostración ni la
consola de Cloudinary con el API Secret.
