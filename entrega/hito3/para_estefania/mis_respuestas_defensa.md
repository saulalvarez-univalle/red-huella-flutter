# Mis respuestas para la defensa — Estefania Laredo

Prepáralas con tus palabras. La columna "Dónde mirarlo" te dice qué archivo
abrir para entenderlo antes de la defensa (está todo en el repositorio).

| Pregunta | Mi respuesta (con mis palabras) | Dónde mirarlo |
|---|---|---|
| ¿Qué validaciones tiene la solicitud de adopción? | | `lib/views/request_view.dart`, `lib/widgets/form_fields.dart` |
| ¿Cómo ve el usuario que algo carga o falla? | | `lib/widgets/screen_state.dart` |
| ¿Cómo se guardan los favoritos sin conexión? | | `lib/data/local/` |
| ¿Cuáles son los 3 casos de prueba y qué resultado te dieron? | | tu `docs/qa/resultados_estefania.md` |
| ¿Qué cambiarías de la interfaz? | | tu `docs/qa/revision_ux.md` |
| ¿Por qué el mapa no muestra coordenadas? | | `lib/widgets/mapa_refugio.dart` |
| ¿Qué aportaste tú al proyecto? | | tus PR en GitHub y tus tarjetas en Trello |

Pistas para ubicarte (no para copiar):
- Teléfono, tipo de vivienda y motivación son los campos validados.
- Favoritos usa SQLite (base local del celular), no Firestore.
- El mapa usa OpenStreetMap y muestra dirección + marcador.
