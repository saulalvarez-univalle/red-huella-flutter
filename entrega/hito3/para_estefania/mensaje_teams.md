Hola Tefi 👋 Te paso lo que te falta para la entrega final (Tarea 3, **miércoles 09/12 a las 12:00**). Lo de GitHub, Trello y tu revisión de UX ya está ✅, ¡gracias!

Sobre lo que preguntaste: el proyecto donde me pusiste de propietario es TurnoYa-AlvarezLaredo (de la otra materia). Para Red Huella hace falta un proyecto Firebase nuevo y separado, por eso el paso 1.

**1. Proyecto Firebase (lo más urgente, ~10 min, hoy si puedes)**
Mi cuenta llegó al límite de proyectos, así que lo creas tú con tu cuenta de Google:
a) Entra a https://console.firebase.google.com
b) "Crear un proyecto" → nombre: Red Huella Flutter → puedes desactivar Google Analytics → Crear.
c) ⚙️ Configuración del proyecto → Usuarios y permisos → Agregar miembro → mi correo de la U (el mismo de TurnoYa) → rol **Propietario**.
d) Menú Authentication → Comenzar → Correo electrónico/contraseña → Habilitar → Guardar.
e) Mándame por aquí el **ID del proyecto** (sale en Configuración del proyecto, algo como red-huella-flutter-1a2b3).
⚠️ No me mandes contraseñas ni claves, solo el ID. Yo me encargo de Firestore, reglas y datos de prueba.

**2. Ejecutar las 3 pruebas (RH-12)**
Te adjunto *resultados_estefania.md*. Haz tú los 3 casos y anota lo que veas:
1) Entrar con contraseña incorrecta → debe salir un mensaje claro.
2) Enviar una solicitud de adopción y repetirla → la segunda debe rechazarse.
3) Guardar una mascota en Favoritos, cerrar la app y volver a abrir → debe seguir ahí.
Si no puedes instalar Flutter en tu compu, lo hacemos juntos en la mía (tú manejas la app y tomas las capturas). Las cuentas de prueba están en docs/qa/datos_demo.md del repo.

**3. Subirlo a GitHub con tu cuenta**
- Copia *resultados_estefania.md* a docs/qa/ y tus capturas a docs/evidencias/estefania/
- En docs/informe.md, sección 5, completa tu fila de aportes y borra la línea "_Ejecución de los casos por Estefania Laredo: pendiente (RH-12)._"
- Rama nueva y PR:
  git switch main && git pull
  git switch -c estefania/resultados-pruebas
  git add docs
  git commit -m "docs: resultados de mis pruebas funcionales"
  git push -u origin estefania/resultados-pruebas
  → En GitHub: Compare & pull request → Create pull request. Yo lo reviso y lo fusiono.

**4. Trello**
Mueve RH-12 a "En revisión" y pega el enlace de tu PR en un comentario.

**5. Defensa**
Te adjunto *mis_respuestas_defensa.md*: llénalo con tus palabras (abre los archivos que indica para entenderlos). Si quieres, súbelo también en tu PR como docs/qa/respuestas_defensa_estefania.md.

**6. Video (los dos juntos, RH-14)**
Grabamos siguiendo docs/guion_demo.md; cada uno explica su parte con su voz. ¿Te parece mañana martes 08/12? Dime a qué hora puedes.

Cualquier duda me escribes 🙌
