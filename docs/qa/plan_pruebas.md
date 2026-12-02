# Plan de pruebas funcionales — Red Huella Flutter (MVP)

Este plan cubre el recorrido completo del MVP y los tres casos obligatorios
del sprint (`RH-12`). Las columnas de **Resultado real**, **Estado** y
**Evidencia** quedan en blanco de forma intencional para completarse al
ejecutar las pruebas sobre la app integrada.

## 1. Entorno y precondiciones

- Emuladores de Firebase activos con proyecto `demo-redhuella-flutter` (Auth
  puerto `9099`, Firestore puerto `8085`) y reglas `firestore.rules` cargadas.
- Datos sintéticos sembrados con `node tool/sembrar_demo.mjs` (ver cuentas,
  refugios y mascotas en `docs/qa/datos_demo.md`).
- App compilada con `--dart-define=USAR_EMULADORES=true` en emulador Android
  (conexión a `10.0.2.2`).
- Conexión a internet disponible para cargar teselas OSM y subir una foto de
  prueba a Cloudinary en el recorrido de refugio.

---

## 2. Recorrido completo del MVP

### A. Flujo principal — Rol `Adoptante`

1. **Protección de rutas:** abrir la app sin sesión iniciada; verificar que
   redirige automáticamente a `/login`.
2. **Inicio de sesión:** ingresar con la cuenta adoptante de `docs/qa/datos_demo.md`.
   Verificar que navega al catálogo `/mascotas`.
3. **Catálogo filtrado:** comprobar que se listan las 6 mascotas disponibles
   de los 3 refugios verificados y activos (Cochabamba, La Paz y Santa Cruz).
4. **Detalle de mascota:** seleccionar a `Luna` (`/mascotas/mas-luna`).
   Verificar foto, ficha completa y datos del refugio `Refugio Patitas del Valle`.
5. **Mapa del refugio:** tocar la opción para ver la ubicación
   (`/refugios/alb-cochabamba/mapa`). Verificar que aparece el mapa OSM con el
   marcador en el refugio, la atribución visible `© OpenStreetMap contributors`
   y **sin** coordenadas numéricas mostradas como texto.
6. **Favoritos en SQLite (sin conexión):** marcar a `Luna` como favorita, abrir
   `/favoritos` y comprobar que aparece en la lista. Cerrar y volver a abrir la
   app (incluso sin red) y verificar que `Luna` persiste en `/favoritos`.
7. **Solicitud de adopción:** desde el detalle de `Luna`, abrir
   `/mascotas/mas-luna/solicitud`, completar el formulario válido y enviar.
   Verificar confirmación y presencia de la solicitud con estado `Pendiente` en
   `/mis-solicitudes`.
8. **Cierre de sesión:** cerrar sesión y verificar que la app vuelve a `/login`
   e impide volver atrás a `/mascotas`.

### B. Flujo complementario — Rol `Albergue/Refugio`

1. Iniciar sesión con la cuenta refugio de `docs/qa/datos_demo.md`.
2. Abrir `/publicar`, llenar los datos de una mascota nueva y elegir una foto
   JPG/PNG de la galería del emulador.
3. Confirmar la publicación: verificar indicador de progreso/carga, subida
   *unsigned* a Cloudinary (`res.cloudinary.com/.../redhuella-flutter-demo/...`)
   y aparición de la nueva mascota en `/mascotas`.
4. Cerrar sesión.

---

## 3. Casos de prueba obligatorios

### CP-01: Flujo correcto de adopción y favoritos (camino feliz)

- **Objetivo:** verificar que un adoptante puede iniciar sesión, consultar una
  mascota de refugio verificado, ver el mapa OSM, guardar favorito en SQLite y
  registrar una solicitud `Pendiente` en Firestore.
- **Precondiciones:** emuladores sembrados (`tool/sembrar_demo.mjs`), sin
  sesión activa y sin solicitudes previas del adoptante para `mas-luna`.
- **Datos de prueba:**
  - Cuenta: adoptante de `docs/qa/datos_demo.md` (`adoptante@redhuella.test`).
  - Mascota: `Luna` (`mas-luna`, refugio `alb-cochabamba`).
  - Solicitud:
    - Nombre: `Camila Rojas`
    - Teléfono: `70712345`
    - Tipo de vivienda: `Casa`
    - Motivación: `Tenemos patio cerrado y experiencia previa cuidando perros adoptados.`
- **Pasos:**
  1. Abrir la app y verificar redirección a `/login`.
  2. Iniciar sesión con la cuenta adoptante de prueba.
  3. Abrir la ficha de `Luna` desde `/mascotas`.
  4. Abrir el mapa del refugio desde el detalle y volver al detalle.
  5. Marcar a `Luna` como favorita y verificar en `/favoritos`.
  6. Abrir el formulario de solicitud, ingresar los datos de prueba y enviar.
  7. Consultar `/mis-solicitudes` y luego cerrar sesión.
- **Resultado esperado:**
  - El catálogo muestra solo mascotas disponibles de refugios verificados.
  - El mapa OSM renderiza el marcador y la atribución `© OpenStreetMap contributors`, sin coordenadas en texto.
  - `Luna` aparece en `/favoritos` y persiste al reiniciar la app.
  - Se crea un documento en `solicitudes_adopcion` con `estado: "Pendiente"`,
    `adoptanteUserId` igual al usuario autenticado y `albergueId: "alb-cochabamba"`.
  - La solicitud se visualiza en `/mis-solicitudes` y al cerrar sesión se regresa a `/login`.
- **Resultado real:**
- **Estado (Aprobado / Fallido):**
- **Evidencia (captura / log):**

---

### CP-02: Inicio de sesión con credenciales incorrectas

- **Objetivo:** verificar que Firebase Auth rechaza credenciales inválidas y la
  app traduce el error a un mensaje comprensible en español sin quedar bloqueada.
- **Precondiciones:** app en `/login` sin sesión activa; emulador Auth
  ejecutándose.
- **Datos de prueba:**
  - Correo: `adoptante@redhuella.test`
  - Contraseña incorrecta: `ClaveEquivocada999`
- **Pasos:**
  1. En `/login`, escribir el correo de prueba y la contraseña incorrecta.
  2. Presionar el botón de iniciar sesión.
  3. Observar el indicador de carga y el mensaje de error.
  4. Intentar navegar o recargar `/mascotas`.
- **Resultado esperado:**
  - Se muestra brevemente el indicador de carga y luego el mensaje en español
    `Correo o contraseña incorrectos.` (sin códigos técnicos de Firebase).
  - La sesión no se inicia y la app permanece en `/login` sin acceso a rutas protegidas.
  - El formulario queda habilitado para reintentar.
- **Resultado real:**
- **Estado (Aprobado / Fallido):**
- **Evidencia (captura / log):**

---

### CP-03: Solicitud con formulario inválido y solicitud duplicada

- **Objetivo:** verificar tanto las validaciones locales del formulario de
  solicitud como la regla de negocio que impide registrar una segunda solicitud
  activa sobre la misma mascota.
- **Precondiciones:** sesión iniciada como `adoptante@redhuella.test`; para la
  parte B ya existe la solicitud `Pendiente` sobre `Luna` (`mas-luna`) creada
  en CP-01.
- **Datos de prueba:**
  - Parte A (formulario inválido):
    - Nombre: *(vacío)*
    - Teléfono: `12345` *(no cumple 8 dígitos bolivianos iniciados en 6 o 7)*
    - Tipo de vivienda: `Departamento`
    - Motivación: `Me gusta mucho.` *(menos de 20 caracteres)*
  - Parte B (solicitud duplicada con datos válidos):
    - Mascota: `Luna` (`mas-luna`)
    - Nombre: `Camila Rojas`
    - Teléfono: `70712345`
    - Tipo de vivienda: `Casa`
    - Motivación: `Reintento de solicitud para verificar bloqueo de duplicados.`
- **Pasos:**
  1. Abrir `/mascotas/mas-luna/solicitud`.
  2. Ingresar los datos de la Parte A y presionar enviar.
  3. Corregir los campos con los datos válidos de la Parte B y presionar enviar.
  4. Consultar `/mis-solicitudes`.
- **Resultado esperado:**
  - Parte A: el formulario bloquea el envío y muestra mensajes de validación en
    español junto a los campos inválidos (nombre obligatorio, teléfono inválido,
    motivación mínima de 20 caracteres). No se escribe en Firestore.
  - Parte B: el repositorio detecta la solicitud activa existente para
    `mas-luna` y muestra el mensaje claro en español
    `Ya tienes una solicitud activa para esta mascota.`.
  - En `/mis-solicitudes` sigue existiendo únicamente una solicitud para `Luna`.
- **Resultado real:**
- **Estado (Aprobado / Fallido):**
- **Evidencia (captura / log):**
