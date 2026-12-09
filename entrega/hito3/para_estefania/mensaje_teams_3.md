Tefi, ya está todo listo en el repo para que hagas tu parte. Fecha límite: miércoles 09/12 a las 12:00. Te adjunto 3 archivos: red-huella-v2.zip (la app; va en zip porque Teams bloquea los .apk, y ya trae tus mejoras de UX), resultados_estefania.md y mis_respuestas_defensa.md (plantillas para llenar).

PASO 1 — Instalar la app en tu celular Android
Descarga red-huella-v2.zip desde este chat en tu celular, ábrelo (Archivos/Files lo descomprime) y toca red-huella-v2.apk (si te pide permiso para "instalar apps desconocidas", acéptalo solo para este archivo). Si tenías la versión anterior, se actualiza sola. La contraseña de la cuenta de prueba adoptante@redhuella.test te la paso aparte.

PASO 2 — Las 3 pruebas (RH-12), con captura de cada una
Prueba 1: Contraseña incorrecta → debe salir "Correo o contraseña incorrectos." Toca también "¿Olvidaste tu contraseña?" (tu mejora).
Prueba 2: Entra bien → elige una mascota → "Solicitar adopción" → llena y envía. Repite con la misma mascota → debe rechazarse y aparecer el botón "Ver mis solicitudes" (tu mejora).
Prueba 3: Guarda una mascota en Favoritos → cierra la app por completo → ábrela → Favoritos: debe seguir ahí.
Anota en la plantilla resultados_estefania.md lo que TÚ viste (fecha, pasos, resultado, si pasó). Si algo falla, anótalo tal cual.
Si no tienes Android, lo hacemos juntos en clase con el mío y tú manejas y anotas.

PASO 3 — Subir todo desde la web de GitHub (sin instalar nada)
En github.com/saulalvarez-univalle/red-huella-flutter, con tu cuenta:
• Add file → Create new file → nombre: docs/qa/resultados_estefania.md → pega la plantilla llena → abajo elige "Create a new branch for this commit and start a pull request" → rama: estefania/resultados-pruebas → Propose changes.
• Cambia a tu rama estefania/resultados-pruebas → entra a docs/evidencias → Add file → Upload files → sube tus capturas dentro de una carpeta estefania/ (escribe estefania/ antes del nombre).
• En tu rama abre docs/informe.md → lápiz ✏️ → sección 5 "Aportes del equipo": escribe tu aporte (creaste el proyecto Firebase, revisión de UX, pruebas en celular) y borra la línea "Ejecución de los casos por Estefania Laredo: pendiente (RH-12)." → Commit changes.
• En tu rama: Add file → Create new file → docs/qa/respuestas_defensa_estefania.md → pega mis_respuestas_defensa.md con tus respuestas.
• Pull requests → New pull request → base: main, compare: estefania/resultados-pruebas → Create pull request. Yo lo reviso y lo fusiono.

PASO 4 — Trello
Mueve RH-12 a "En revisión" y pega el enlace de tu PR en un comentario.

PASO 5 — Preparar la defensa
Llena mis_respuestas_defensa.md con tus palabras. Tus temas: validaciones del formulario, cómo se ve la carga y los errores, favoritos en SQLite (funcionan sin internet), las 3 pruebas y tus mejoras de UX. Todo está explicado en docs/guia_defensa.md del repo.

PASO 6 — Video juntos (RH-14), 5–7 min
Tu parte (según docs/guion_demo.md): inicio de sesión con errores y "¿Olvidaste tu contraseña?", catálogo desde Firestore, detalle y mapa del refugio, y la solicitud con el duplicado y "Ver mis solicitudes". Lo grabamos en una llamada de Teams compartiendo pantalla. ¿A qué hora puedes hoy o mañana temprano?

Cualquier duda me escribes 🙌
