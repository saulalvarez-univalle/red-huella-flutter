# Pasos para Estefania Laredo

Tu parte del proyecto, en el orden en que conviene hacerla. Todo con **tu
propia cuenta**: así queda registrado como aporte tuyo en GitHub y Firebase.

## 1. Proyecto Firebase (10 minutos)

La cuenta de Saul alcanzó el límite de proyectos de Google Cloud, así que el
proyecto del equipo lo creas tú.

1. Entra a https://console.firebase.google.com con tu cuenta de Google.
2. **Crear un proyecto** → nombre `Red Huella Flutter` → puedes desactivar
   Google Analytics → **Crear proyecto**.
3. En el proyecto: ⚙️ **Configuración del proyecto** → **Usuarios y permisos**
   → **Agregar miembro** → el correo de Saul → rol **Propietario**.
4. En el menú **Authentication** → **Comenzar** → **Correo electrónico/contraseña**
   → **Habilitar** → **Guardar**.
5. Envía a Saul el **ID del proyecto** (aparece en Configuración del proyecto,
   por ejemplo `red-huella-flutter-1a2b3`).

Saul (con Claude) se encarga del resto: crear Firestore, cargar las reglas,
registrar la app Android y sembrar los datos de demostración.

## 2. GitHub (15 minutos)

1. Si no tienes cuenta, créala en https://github.com/signup y envía tu
   usuario a Saul para que te invite como colaboradora.
2. Acepta la invitación (te llega al correo).
3. Clona el repositorio y crea tu rama:

```bash
git clone https://github.com/saulalvarez-univalle/red-huella-flutter.git
```

```bash
cd red-huella-flutter
```

```bash
git switch -c estefania/pruebas-ux
```

## 3. Tu aporte: pruebas y revisión de UX (RH-11 y RH-12)

1. Instala la app en el emulador (ver `README.md`, sección Ejecutar) y repite
   los 3 casos de `docs/informe.md` §4. Anota tus resultados reales en
   `docs/qa/resultados_estefania.md` (fecha, paso, resultado, captura).
2. Revisa la interfaz y anota tus observaciones en `docs/qa/revision_ux.md`:
   qué se entiende bien, qué confunde y qué cambiarías.
3. En `docs/informe.md`, completa tu fila de la tabla "Aportes del equipo" y
   quita la línea "_Ejecución de los casos por Estefania Laredo: pendiente_".
4. Sube tus cambios y abre tu Pull Request:

```bash
git add docs
```

```bash
git commit -m "docs: resultados de pruebas y revisión de UX"
```

```bash
git push -u origin estefania/pruebas-ux
```

Luego en GitHub: **Compare & pull request** → base `main` → **Create pull
request**. Saul lo revisa y lo fusiona.

5. En Trello, mueve RH-11 y RH-12 a **En revisión** con el enlace a tu PR.

## 4. Video (con Saul)

Grábenlo juntos siguiendo `docs/guion_demo.md`. Cada uno explica su parte con
su voz. Prepara las respuestas de tu columna en `docs/guia_defensa.md`.
